import XCTest

@testable import Equilibrium

final class ModelTests: XCTestCase {
  func testMedianPreservesZero() {
    var a = Moment()
    a.recoveryMinutes = 0
    var b = Moment()
    b.recoveryMinutes = 20
    XCTAssertEqual(Moment.median([a, b]), 10)
    XCTAssertNil(Moment.median([]))
  }
  func testLinkedSOSCountedOnce() {
    var sos = Moment()
    sos.kind = "sos"
    var reflection = Moment()
    reflection.linkedSOS = sos.id
    XCTAssertEqual(Moment.week([sos, reflection]).count, 1)
  }
  func testMissingStaysMissing() throws {
    let r = try JSONDecoder().decode(
      Moment.self,
      from: Data(#"{"id":"web","occurredAt":"2026-10-17","narrative":"A moment"}"#.utf8))
    XCTAssertNil(r.goalMet)
    XCTAssertNil(r.recoveryMinutes)
  }
  @MainActor func testPersistenceAndMerge() throws {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    defer { try? FileManager.default.removeItem(at: url) }
    let store = Store(url: url)
    let a = Moment()
    XCTAssertTrue(store.save(a))
    XCTAssertEqual(Store(url: url).records.count, 1)
    try store.merge(JSONEncoder().encode(Backup(records: [a, a])))
    XCTAssertEqual(store.records.count, 1)
  }
  @MainActor func testCorruptStorePreserved() throws {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    defer { try? FileManager.default.removeItem(at: url) }
    let data = Data("broken".utf8)
    try data.write(to: url)
    let store = Store(url: url)
    XCTAssertFalse(store.save(Moment()))
    XCTAssertEqual(try Data(contentsOf: url), data)
  }
}
