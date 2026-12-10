import Foundation
import SwiftUI

struct Moment: Codable, Identifiable, Equatable {
  var id = UUID().uuidString
  var occurredAt = Self.day(Date())
  var narrative = ""
  var title: String?
  var kind: String? = "incident"
  var emotion: String?
  var trigger: String?
  var automaticThought: String?
  var response: String?
  var responseGoal: String?
  var goalMet: Bool?
  var regulationAttempt: String?
  var recoveryMinutes: Double?
  var linkedSOS: String?
  var displayTitle: String {
    title.flatMap { $0.isEmpty ? nil : $0 }
      ?? (narrative.isEmpty ? "A moment to pause" : String(narrative.prefix(65)))
  }
  static func day(_ date: Date) -> String {
    let f = DateFormatter()
    f.calendar = Calendar(identifier: .gregorian)
    f.locale = Locale(identifier: "en_US_POSIX")
    f.dateFormat = "yyyy-MM-dd"
    return f.string(from: date)
  }
  static func week(_ records: [Moment], now: Date = Date()) -> [Moment] {
    let start = day(Calendar.current.date(byAdding: .day, value: -6, to: now)!)
    let links = Set(records.filter { $0.kind != "sos" }.compactMap(\.linkedSOS))
    return records.filter {
      $0.occurredAt >= start && $0.occurredAt <= day(now)
        && !($0.kind == "sos" && links.contains($0.id))
    }
  }
  static func median(_ records: [Moment]) -> Double? {
    let n = records.compactMap(\.recoveryMinutes).filter { $0.isFinite && $0 >= 0 }.sorted()
    guard !n.isEmpty else { return nil }
    return (n[(n.count - 1) / 2] + n[n.count / 2]) / 2
  }
}
struct Backup: Codable { var records: [Moment] }
@MainActor final class Store: ObservableObject {
  @Published private(set) var records: [Moment] = []
  @Published var error: String?
  private var readable = true
  let url: URL
  init(url: URL? = nil) {
    self.url = url ?? URL.documentsDirectory.appending(path: "equilibrium.json")
    do {
      if FileManager.default.fileExists(atPath: self.url.path) {
        records = try JSONDecoder().decode(Backup.self, from: Data(contentsOf: self.url)).records
      }
    } catch {
      readable = false
      self.error =
        "Your saved data could not be read. It has been preserved. Restore a valid backup before saving new moments."
    }
  }
  func commit(_ next: [Moment]) -> Bool {
    guard readable else {
      error = "Saved data is unreadable and has been preserved."
      return false
    }
    do {
      let data = try JSONEncoder().encode(Backup(records: next))
      try data.write(to: url, options: [.atomic, .completeFileProtection])
      records = next
      return true
    } catch {
      self.error = "Could not save: \(error.localizedDescription)"
      return false
    }
  }
  func save(_ record: Moment) -> Bool {
    var next = records
    if let i = next.firstIndex(where: { $0.id == record.id }) {
      next[i] = record
    } else {
      next.insert(record, at: 0)
    }
    return commit(next)
  }
  func merge(_ data: Data) throws {
    guard data.count <= 5_000_000 else { throw CocoaError(.fileReadTooLarge) }
    let incoming = try JSONDecoder().decode(Backup.self, from: data).records
    guard
      incoming.allSatisfy({
        !$0.id.isEmpty && $0.occurredAt.count == 10
          && ($0.recoveryMinutes == nil || (0...1440).contains($0.recoveryMinutes!))
      })
    else { throw CocoaError(.coderInvalidValue) }
    var next = records
    var ids = Set(next.map(\.id))
    for r in incoming where ids.insert(r.id).inserted { next.append(r) }
    let wasReadable = readable
    readable = true
    if !commit(next) {
      readable = wasReadable
      throw CocoaError(.fileWriteUnknown)
    }
  }
}

/// Where the app keeps its data. Normally the real places: the moments file in
/// Documents and `UserDefaults.standard` for the draft and intention.
///
/// UI tests launch with `--ui-test-sandbox`, which moves both somewhere the
/// user's data never is: a file under the temporary directory and a separate
/// defaults suite. Adding `--ui-test-reset` empties that sandbox first, so a
/// test starts from nothing; a relaunch without it keeps what the test saved.
struct DataLocation {
  static let sandboxArgument = "--ui-test-sandbox"
  static let resetArgument = "--ui-test-reset"
  static let sandboxSuite = "equilibrium.ui-test"

  /// `nil` means the Store's default file in Documents.
  let storeURL: URL?
  let defaults: UserDefaults

  init(arguments: [String], temporaryDirectory: URL = FileManager.default.temporaryDirectory) {
    guard arguments.contains(Self.sandboxArgument),
      let suite = UserDefaults(suiteName: Self.sandboxSuite)
    else {
      storeURL = nil
      defaults = .standard
      return
    }
    let url = temporaryDirectory.appending(path: "equilibrium-ui-test.json")
    if arguments.contains(Self.resetArgument) {
      try? FileManager.default.removeItem(at: url)
      suite.removePersistentDomain(forName: Self.sandboxSuite)
    }
    storeURL = url
    defaults = suite
  }

  /// Resolved once per launch, before the Store is created.
  @MainActor static let current = DataLocation(arguments: ProcessInfo.processInfo.arguments)
}
