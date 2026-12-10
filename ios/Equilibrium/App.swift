import SwiftUI
import UniformTypeIdentifiers

private let forest = Color(red: 0.20, green: 0.37, blue: 0.29)

@main struct EquilibriumApp: App {
  @StateObject private var store = Store(url: DataLocation.current.storeURL)
  var body: some Scene {
    WindowGroup {
      RootView().environmentObject(store).defaultAppStorage(DataLocation.current.defaults)
        .tint(forest)
    }
  }
}
struct RootView: View {
  @EnvironmentObject var store: Store
  var body: some View {
    TabView {
      NavigationStack { HomeView() }.tabItem { Label("Home", systemImage: "leaf") }
      NavigationStack { SOSView() }.tabItem { Label("SOS", systemImage: "hand.raised") }
      NavigationStack { HistoryView() }.tabItem { Label("Reflections", systemImage: "book.closed") }
      NavigationStack { ProgressView() }.tabItem { Label("Progress", systemImage: "chart.bar") }
    }
    .alert(
      "Your data",
      isPresented: Binding(get: { store.error != nil }, set: { if !$0 { store.error = nil } })
    ) {
      Button("OK") { store.error = nil }
    } message: {
      Text(store.error ?? "")
    }
  }
}
struct HomeView: View {
  @EnvironmentObject var store: Store
  @AppStorage("intention") var intention = ""
  @State private var reflecting = false
  var body: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: 24) {
        Text("A little space between\nfeeling and acting.").font(.largeTitle.weight(.semibold))
          .fontDesign(.serif)
        Text("You don’t have to get it right every time. Start with a pause.").foregroundStyle(
          .secondary)
        NavigationLink {
          SOSView()
        } label: {
          VStack(alignment: .leading, spacing: 12) {
            Label("I’m triggered", systemImage: "hand.raised.fill").font(.title2.bold())
            Text("Find your footing, one breath at a time.")
            Text("Take a pause →").font(.headline)
          }.frame(maxWidth: .infinity, alignment: .leading).padding(24).background(
            forest, in: RoundedRectangle(cornerRadius: 24)
          ).foregroundStyle(.white)
        }.buttonStyle(.plain)
        Button {
          reflecting = true
        } label: {
          Label("Reflect on a moment", systemImage: "square.and.pencil").frame(maxWidth: .infinity)
            .padding(10)
        }.buttonStyle(.borderedProminent)
        VStack(alignment: .leading, spacing: 12) {
          Text("YOUR PRACTICE").font(.caption.weight(.semibold)).foregroundStyle(.secondary)
          TextField("What would you like to practise?", text: $intention, axis: .vertical)
          Text("An intention, not a test.").font(.caption).foregroundStyle(.secondary)
        }.padding().background(
          Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 20))
        Text("This week").font(.title2.bold())
        Text("\(Moment.week(store.records).count) moments noticed").font(.headline)
        Text("Your reflections stay on this device. No account or AI service is connected.").font(
          .footnote
        ).foregroundStyle(.secondary)
      }.padding(24)
    }.background(Color(.systemGroupedBackground)).navigationTitle("Equilibrium")
      .navigationBarTitleDisplayMode(.inline)
      .toolbar {
        NavigationLink {
          SettingsView()
        } label: {
          Image(systemName: "gearshape")
        }.accessibilityLabel("Settings and backups")
      }
      .sheet(isPresented: $reflecting) { NavigationStack { ReflectionView() } }
  }
}
struct ReflectionView: View {
  @EnvironmentObject var store: Store
  @Environment(\.dismiss) private var dismiss
  @AppStorage("reflectionDraft") private var draft = ""
  @State var moment = Moment()
  @State private var recovery = ""
  @State private var discard = false
  @State private var validation = ""
  var editing = false
  func field(_ key: WritableKeyPath<Moment, String?>) -> Binding<String> {
    Binding(get: { moment[keyPath: key] ?? "" }, set: { moment[keyPath: key] = $0 })
  }
  var body: some View {
    Form {
      Section("1 · What happened?") {
        TextField("Describe the moment in your own words", text: $moment.narrative, axis: .vertical)
          .lineLimit(4...10)
          .accessibilityIdentifier("reflection.narrative")
        DatePicker(
          "Date",
          selection: Binding(get: { dateValue }, set: { moment.occurredAt = Moment.day($0) }),
          in: ...Date(), displayedComponents: .date)
        TextField("A title (optional)", text: field(\.title))
      }
      Section("2 · Notice") {
        TextField("What triggered you?", text: field(\.trigger), axis: .vertical)
        TextField("What did it mean to you?", text: field(\.automaticThought), axis: .vertical)
        TextField("What were you feeling?", text: field(\.emotion))
      }
      Section("3 · Respond") {
        TextField("What was your goal?", text: field(\.responseGoal), axis: .vertical)
        TextField("What did you do?", text: field(\.response), axis: .vertical)
        TextField("What helped you pause?", text: field(\.regulationAttempt), axis: .vertical)
        if !(moment.responseGoal ?? "").trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
          Picker("Did your response meet your goal?", selection: $moment.goalMet) {
            Text("Not recorded").tag(nil as Bool?)
            Text("Yes").tag(true as Bool?)
            Text("No").tag(false as Bool?)
          }
        }
        TextField("Recovery in minutes (optional)", text: $recovery).keyboardType(.decimalPad)
        Text("Skip anything you don’t know. Missing answers stay missing.").font(.caption)
          .foregroundStyle(.secondary)
      }
      if !validation.isEmpty { Text(validation).foregroundStyle(.red) }
      Button("Save reflection") { save() }.disabled(
        moment.narrative.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
    }.navigationTitle(editing ? "Edit reflection" : "Reflect").navigationBarTitleDisplayMode(
      .inline
    )
    .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Close") { discard = true } } }
    .confirmationDialog("Close this reflection?", isPresented: $discard, titleVisibility: .visible)
    {
      Button("Keep draft and close") {
        persistDraft()
        dismiss()
      }
      Button("Discard changes", role: .destructive) {
        if !editing { draft = "" }
        dismiss()
      }
    }
    .onAppear {
      if !editing, moment.narrative.isEmpty, let data = draft.data(using: .utf8),
        let saved = try? JSONDecoder().decode(Moment.self, from: data)
      {
        moment = saved
      }
      recovery = moment.recoveryMinutes.map { String($0) } ?? ""
    }
    .onChange(of: moment) { _, _ in persistDraft() }
    .onChange(of: recovery) { _, _ in persistDraft() }
    .interactiveDismissDisabled()
  }
  var dateValue: Date {
    let f = DateFormatter()
    f.calendar = Calendar(identifier: .gregorian)
    f.locale = Locale(identifier: "en_US_POSIX")
    f.dateFormat = "yyyy-MM-dd"
    return f.date(from: moment.occurredAt) ?? Date()
  }
  func persistDraft() {
    if !editing {
      var copy = moment
      copy.recoveryMinutes = Double(recovery)
      if let data = try? JSONEncoder().encode(copy) {
        draft = String(decoding: data, as: UTF8.self)
      }
    }
  }
  func save() {
    if !recovery.isEmpty {
      guard let n = Double(recovery), n.isFinite, (0...1440).contains(n) else {
        validation = "Use a recovery time between 0 and 1440 minutes."
        return
      }
      moment.recoveryMinutes = n
    } else {
      moment.recoveryMinutes = nil
    }
    if (moment.responseGoal ?? "").trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
      moment.goalMet = nil
    }
    if store.save(moment) {
      if !editing { draft = "" }
      dismiss()
    }
  }
}
struct HistoryView: View {
  @EnvironmentObject var store: Store
  @State private var query = ""
  @State private var adding = false
  var body: some View {
    List {
      ForEach(
        store.records.filter {
          query.isEmpty || $0.narrative.localizedCaseInsensitiveContains(query)
            || $0.displayTitle.localizedCaseInsensitiveContains(query)
        }.sorted { $0.occurredAt > $1.occurredAt }
      ) { r in
        NavigationLink {
          DetailView(id: r.id)
        } label: {
          VStack(alignment: .leading, spacing: 8) {
            Text(r.displayTitle).font(.headline)
            Text("\(r.occurredAt) · \(r.kind == "sos" ? "Pause" : "Reflection")").font(.caption)
              .foregroundStyle(.secondary)
          }.padding(.vertical, 6)
        }
      }
    }.overlay {
      if store.records.isEmpty {
        ContentUnavailableView(
          "Your story starts here", systemImage: "book.closed",
          description: Text("Capture a moment when you’re ready."))
      }
    }.searchable(text: $query).navigationTitle("Reflections")
      .toolbar {
        Button {
          adding = true
        } label: {
          Image(systemName: "plus")
        }.accessibilityLabel("New reflection")
      }
      .sheet(isPresented: $adding) { NavigationStack { ReflectionView() } }
  }
}
struct DetailView: View {
  @EnvironmentObject var store: Store
  @Environment(\.dismiss) var dismiss
  let id: String
  @State private var edit = false
  @State private var deleting = false
  var body: some View {
    if let r = store.records.first(where: { $0.id == id }) {
      List {
        Section(r.occurredAt) { Text(r.narrative) }
        ForEach(
          [
            ("Feeling", r.emotion), ("Trigger", r.trigger), ("What it meant", r.automaticThought),
            ("Goal", r.responseGoal), ("Response", r.response),
            ("What helped", r.regulationAttempt),
          ], id: \.0
        ) { label, value in if let value, !value.isEmpty { Section(label) { Text(value) } } }
        if let n = r.recoveryMinutes { Section("Recovery") { Text("\(n.formatted()) minutes") } }
        Button("Delete moment", role: .destructive) { deleting = true }
      }.navigationTitle(r.displayTitle).navigationBarTitleDisplayMode(.inline)
        .toolbar { if r.kind != "sos" { Button("Edit") { edit = true } } }
        .sheet(isPresented: $edit) { NavigationStack { ReflectionView(moment: r, editing: true) } }
        .confirmationDialog(
          "Delete this moment permanently?", isPresented: $deleting, titleVisibility: .visible
        ) {
          Button("Delete", role: .destructive) {
            if store.commit(store.records.filter { $0.id != id }) { dismiss() }
          }
        }
    }
  }
}
struct SOSView: View {
  @EnvironmentObject var store: Store
  @State private var tool = 0
  @State private var step = 0
  @State private var started: Date?
  @State private var saved = false
  let prompts = [
    "Name 5 things you can see.", "Notice 4 things you can feel.",
    "Listen for 3 things you can hear.", "Notice 2 things you can smell.",
    "Notice 1 thing you can taste.",
  ]
  var body: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: 24) {
        Text("You can pause here.").font(.largeTitle).fontDesign(.serif)
        Text("“I need a moment. I’ll come back to this when I’m ready.”").font(.title2).padding(24)
          .frame(maxWidth: .infinity).background(
            forest.opacity(0.12), in: RoundedRectangle(cornerRadius: 24))
        Picker("Tool", selection: $tool) {
          Text("Ground").tag(0)
          Text("Breathe").tag(1)
          Text("Step away").tag(2)
        }.pickerStyle(.segmented).onChange(of: tool) { _, _ in
          started = nil
          saved = false
        }
        if tool == 0 {
          Text(prompts[step]).font(.title2)
          Button(step == 4 ? "Start again" : "Next sense") { step = (step + 1) % 5 }.buttonStyle(
            .bordered)
        }
        if tool == 1 {
          TimelineView(.periodic(from: .now, by: 1)) { context in
            let elapsed = started.map { Int(context.date.timeIntervalSince($0)) } ?? 0
            VStack(spacing: 16) {
              Image(systemName: "wind").font(.system(size: 60)).foregroundStyle(forest)
              Text(
                started == nil
                  ? "Breathe at a comfortable pace."
                  : elapsed >= 60
                    ? "A minute of space."
                    : elapsed % 10 < 4 ? "Breathe in gently" : "Breathe out gently"
              ).font(.title2)
              if started != nil { Text("\(max(0, 60-elapsed)) seconds") }
            }.frame(maxWidth: .infinity).padding()
          }
          Button(started == nil ? "Start 60 seconds" : "Reset") {
            started = started == nil ? Date() : nil
          }.buttonStyle(.bordered)
        }
        if tool == 2 {
          Text(
            "Find a quieter place. Feel your feet on the floor. Return to the conversation when you feel ready."
          ).font(.title2)
        }
        Button(saved ? "Pause saved" : "Save this pause") {
          var r = Moment()
          r.kind = "sos"
          r.narrative = "Made room for a pause"
          r.regulationAttempt = ["Grounding", "Breathing", "Stepped away"][tool]
          saved = store.save(r)
        }.buttonStyle(.borderedProminent).disabled(saved)
        Text(
          "If you’re in immediate danger, contact local emergency services or someone you trust. Equilibrium is a reflection tool, not emergency care."
        ).font(.footnote).foregroundStyle(.secondary)
      }.padding(24)
    }.navigationTitle("SOS").navigationBarTitleDisplayMode(.inline)
  }
}
struct ProgressView: View {
  @EnvironmentObject var store: Store
  var body: some View {
    let records = Moment.week(store.records)
    let reflections = records.filter { $0.kind != "sos" }
    let eligible = reflections.filter {
      !($0.responseGoal ?? "").trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    let known = eligible.filter { $0.goalMet != nil }
    List {
      Section("Last 7 days") {
        LabeledContent("Moments noticed", value: "\(records.count)")
        LabeledContent("Reflections", value: "\(reflections.count)")
        LabeledContent("SOS pauses", value: "\(records.filter { $0.kind == "sos" }.count)")
      }
      Section("Responding with intention") {
        Text(
          "\(known.filter { $0.goalMet == true }.count) of \(known.count) recorded outcomes met your goal"
        ).font(.headline)
        Text(
          "\(eligible.count-known.count) outcomes missing · \(reflections.count-eligible.count) reflections without a goal"
        ).foregroundStyle(.secondary)
      }
      Section("Recovery") {
        Text(
          Moment.median(records).map { "\($0.formatted()) minutes · median" }
            ?? "No recovery times yet")
        Text(
          "\(records.compactMap(\.recoveryMinutes).count) recorded · \(records.filter { $0.recoveryMinutes == nil }.count) missing"
        ).foregroundStyle(.secondary)
      }
      Section {
        Text(
          "Progress is a practice, not a score. Missing information is never treated as failure."
        ).foregroundStyle(.secondary)
      }
    }.navigationTitle("Progress")
  }
}
struct JSONDocument: FileDocument {
  static var readableContentTypes: [UTType] { [.json] }
  var data: Data
  init(data: Data) { self.data = data }
  init(configuration: ReadConfiguration) throws {
    data = configuration.file.regularFileContents ?? Data()
  }
  func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
    FileWrapper(regularFileWithContents: data)
  }
}
struct SettingsView: View {
  @EnvironmentObject var store: Store
  @State private var exporting = false
  @State private var importing = false
  @State private var deleting = false
  @State private var pending: Data?
  @State private var confirmImport = false
  var body: some View {
    List {
      Section("Your data") {
        Text(
          "Reflections are saved on this device with iOS file protection. There is no cloud sync or live AI. Backups contain your personal reflections; keep them somewhere private."
        )
        Button("Export iOS backup") { exporting = true }
        Button("Import backup") { importing = true }
        Text(
          "Web backups can be imported. This first iOS version imports the core reflection fields; keep your original web backup for additional fields and practice settings."
        ).font(.caption).foregroundStyle(.secondary)
      }
      Section { Button("Delete all iOS data", role: .destructive) { deleting = true } }
    }.navigationTitle("Privacy & backups")
      .fileExporter(
        isPresented: $exporting,
        document: JSONDocument(
          data: (try? JSONEncoder().encode(Backup(records: store.records))) ?? Data()),
        contentType: .json, defaultFilename: "equilibrium-ios"
      ) { result in if case .failure(let e) = result { store.error = e.localizedDescription } }
      .fileImporter(isPresented: $importing, allowedContentTypes: [.json]) { result in
        do {
          let url = try result.get()
          let access = url.startAccessingSecurityScopedResource()
          defer { if access { url.stopAccessingSecurityScopedResource() } }
          let data = try Data(contentsOf: url)
          guard data.count <= 5_000_000 else { throw CocoaError(.fileReadTooLarge) }
          _ = try JSONDecoder().decode(Backup.self, from: data)
          pending = data
          confirmImport = true
        } catch { store.error = "Could not import backup: \(error.localizedDescription)" }
      }
      .confirmationDialog(
        "Merge backup? Existing IDs will be kept.", isPresented: $confirmImport,
        titleVisibility: .visible
      ) {
        Button("Merge") {
          do {
            if let pending { try store.merge(pending) }
            pending = nil
          } catch { store.error = error.localizedDescription }
        }
        Button("Cancel", role: .cancel) { pending = nil }
      }
      .confirmationDialog(
        "Permanently delete all iOS reflections, draft and intention?", isPresented: $deleting,
        titleVisibility: .visible
      ) {
        Button("Delete all", role: .destructive) {
          if store.commit([]) {
            DataLocation.current.defaults.removeObject(forKey: "reflectionDraft")
            DataLocation.current.defaults.removeObject(forKey: "intention")
          }
        }
      }
  }
}
