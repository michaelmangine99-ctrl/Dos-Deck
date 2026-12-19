import AppKit
import SwiftUI
import UniformTypeIdentifiers

struct Game: Codable, Identifiable {
    var id = UUID()
    var title = ""
    var driveC = ""
    var executable = ""
    var dosAlias = ""
    // Optional so saved DOSDeck 1.0 libraries decode without migration.
    var launchArguments: String?
    var driveD = ""
    var cdrom = false
    var fullscreen = false
    var closeOnExit = true
    var useDPad = true
    var cycles = "auto"
    var lastPlayed: Date?
    var seconds = 0
}

struct Library: Codable {
    var games: [Game] = []
    var engine = ""
    var base = ""
    var recentFirst = true
}

struct LaunchError: LocalizedError {
    let message: String
    init(_ message: String) { self.message = message }
    var errorDescription: String? { message }
}

final class Deck: ObservableObject {
    static let folder = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        .appendingPathComponent("DOSDeck", isDirectory: true)
    private let stateURL = Deck.folder.appendingPathComponent("Library.json")
    @Published private(set) var library = Library()
    @Published private(set) var active: UUID?
    @Published var message: String?
    private var child: Process?
    private var readFailed = false

    init() {
        guard FileManager.default.fileExists(atPath: stateURL.path) else { return }
        do {
            library = try JSONDecoder().decode(Library.self, from: Data(contentsOf: stateURL))
        } catch {
            readFailed = true
            message = "The saved games could not be read at \(stateURL.path). \(error.localizedDescription)"
        }
    }

    func commit(_ next: Library) throws {
        guard !readFailed else { throw LaunchError("Restore the saved Library.json and reopen DOSDeck.") }
        try FileManager.default.createDirectory(at: Self.folder, withIntermediateDirectories: true)
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        try encoder.encode(next).write(to: stateURL, options: .atomic)
        library = next
    }

    func update(_ change: (inout Library) -> Void) throws {
        var next = library
        change(&next)
        try commit(next)
    }

    static func choose(directory: Bool, start: String = "", engine: Bool = false) -> String? {
        let panel = NSOpenPanel()
        panel.canChooseDirectories = directory
        panel.canChooseFiles = !directory
        panel.allowsMultipleSelection = false
        panel.treatsFilePackagesAsDirectories = directory
        if !start.isEmpty {
            panel.directoryURL = URL(fileURLWithPath: start, isDirectory: true)
        }
        if engine { panel.message = "Choose DOSBox.app or the DOSBox executable." }
        return panel.runModal() == .OK ? panel.url?.path : nil
    }

    static func engineURL(_ path: String) throws -> URL {
        guard !path.isEmpty else { throw LaunchError("Choose DOSBox in Setup first.") }
        let url = URL(fileURLWithPath: path)
        let executable: URL
        if url.pathExtension.lowercased() == "app" {
            guard let bundled = Bundle(url: url)?.executableURL else {
                throw LaunchError("Could not find the executable inside the selected DOSBox app.")
            }
            executable = bundled
        } else {
            executable = url
        }
        var directory: ObjCBool = false
        guard FileManager.default.fileExists(atPath: executable.path, isDirectory: &directory),
              !directory.boolValue, FileManager.default.isExecutableFile(atPath: executable.path) else {
            throw LaunchError("The selected DOSBox executable could not be opened.")
        }
        return executable
    }

    static func folderURL(_ path: String, name: String) throws -> URL {
        var directory: ObjCBool = false
        guard path.hasPrefix("/"),
              FileManager.default.fileExists(atPath: path, isDirectory: &directory), directory.boolValue,
              !path.contains("\""), path.rangeOfCharacter(from: .newlines) == nil else {
            throw LaunchError("Choose an existing folder for \(name) with no quotation marks or line breaks in its path.")
        }
        return URL(fileURLWithPath: path).resolvingSymlinksInPath().standardizedFileURL
    }

    static func relativeEXE(_ executable: String, root: URL) throws -> String {
        let url = URL(fileURLWithPath: executable).resolvingSymlinksInPath().standardizedFileURL
        let prefix = root.path == "/" ? "/" : root.path + "/"
        var directory: ObjCBool = false
        guard url.path.hasPrefix(prefix),
              FileManager.default.fileExists(atPath: url.path, isDirectory: &directory), !directory.boolValue,
              ["exe", "com", "bat"].contains(url.pathExtension.lowercased()) else {
            throw LaunchError("Choose an EXE, COM, or BAT file inside the C: folder.")
        }
        return String(url.path.dropFirst(prefix.count))
    }

    static func dosPath(_ game: Game, relative: String) throws -> [String] {
        let path = game.dosAlias.trimmingCharacters(in: .whitespacesAndNewlines)
        let components = (path.isEmpty ? relative : path).replacingOccurrences(of: "\\", with: "/")
            .split(separator: "/", omittingEmptySubsequences: false).map(String.init)
        let valid = components.allSatisfy {
            $0.range(of: #"^[A-Za-z0-9_~!#$%()+@^{}'-]{1,8}(\.[A-Za-z0-9_~!#$%()+@^{}'-]{1,3})?$"#,
                     options: .regularExpression) != nil
            && $0.rangeOfCharacter(from: .newlines) == nil
        }
        guard valid, let file = components.last,
              ["exe", "com", "bat"].contains((file as NSString).pathExtension.lowercased()) else {
            throw LaunchError("DOSBox needs an 8.3 DOS path. Mount the folder containing the game EXE as C:, or enter its DOS short path in the DOS path field (for example GAMES~1\\PLAY.EXE).")
        }
        return components
    }

    static func gameCommand(file: String, arguments: String?) throws -> String {
        let raw = arguments ?? ""
        guard raw.unicodeScalars.allSatisfy({ (32...126).contains($0.value) || $0.value == 9 }),
              !raw.contains(where: { "|<>%&".contains($0) }) else {
            throw LaunchError("Use one line of DOS arguments; do not use redirection, pipes, or command separators.")
        }
        let tail = raw.trimmingCharacters(in: .whitespaces)
        guard tail.filter({ $0 == "\"" }).count.isMultiple(of: 2) else {
            throw LaunchError("Close each quoted argument with a matching quote.")
        }
        guard tail.utf8.count <= 125 else {
            throw LaunchError("Use at most 125 characters of DOS arguments.")
        }
        let command = file.lowercased().hasSuffix(".bat") ? "call " + file : file
        return tail.isEmpty ? command : command + " " + tail
    }

    static func configuration(_ game: Game, mapping: Bool) throws -> String {
        var commands: [String] = []
        if !mapping {
            let root = try folderURL(game.driveC, name: "C:")
            let relative = try relativeEXE(game.executable, root: root)
            let path = try dosPath(game, relative: relative)
            commands.append("mount c \"\(game.driveC)\"")
            if !game.driveD.isEmpty {
                _ = try folderURL(game.driveD, name: "D:")
                commands.append("mount d \"\(game.driveD)\"" + (game.cdrom ? " -t cdrom" : ""))
            }
            commands.append("C:")
            if path.count > 1 {
                commands.append("cd " + path.dropLast().joined(separator: "\\"))
            }
            guard let file = path.last else { throw LaunchError("Choose a game executable.") }
            commands.append(try gameCommand(file: file, arguments: game.launchArguments))
            if game.closeOnExit { commands.append("exit") }
        }

        let cycles = ["auto", "max", "fixed 3000", "fixed 10000", "fixed 30000"]
            .contains(game.cycles) ? game.cycles : "auto"
        return """
        [sdl]
        fullscreen=\(!mapping && game.fullscreen)
        fullresolution=desktop
        output=opengl
        mapperfile=controls.map

        [dosbox]
        machine=svga_s3

        [cpu]
        cycles=\(cycles)

        [joystick]
        joysticktype=\(game.useDPad ? "fcs" : "auto")
        buttonwrap=false

        [autoexec]
        \(commands.joined(separator: "\n"))

        """
    }

    func run(_ game: Game, mapping: Bool) throws {
        guard active == nil else { throw LaunchError("Close the current DOSBox window first.") }
        let engine = try Self.engineURL(library.engine)
        let config = try Self.configuration(game, mapping: mapping)
        let directory = Self.folder.appendingPathComponent("Profiles/\(game.id.uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let configURL = directory.appendingPathComponent("dosbox.conf")
        try config.write(to: configURL, atomically: true, encoding: .utf8)
        let logURL = directory.appendingPathComponent("DOSBox.log")
        try Data().write(to: logURL)
        let log = try FileHandle(forWritingTo: logURL)
        let process = Process()
        process.executableURL = engine
        process.currentDirectoryURL = directory
        process.arguments = ["-conf", configURL.path] + (mapping ? ["-startmapper"] : [])
        process.standardOutput = log
        process.standardError = log
        let started = Date()
        process.terminationHandler = { [weak self] finished in
            try? log.close()
            let status = finished.terminationStatus
            DispatchQueue.main.async {
                guard let self = self else { return }
                self.active = nil
                self.child = nil
                if status != 0 {
                    self.message = "DOSBox exited with status \(status). See \(logURL.path)."
                    return
                }
                guard !mapping else { return }
                do {
                    try self.update { library in
                        if let index = library.games.firstIndex(where: { $0.id == game.id }) {
                            library.games[index].lastPlayed = started
                            library.games[index].seconds += Int(Date().timeIntervalSince(started))
                        }
                    }
                } catch {
                    self.message = error.localizedDescription
                }
            }
        }
        do {
            try process.run()
        } catch {
            try? log.close()
            throw LaunchError("DOSBox could not start. \(error.localizedDescription)")
        }
        child = process
        active = game.id
    }
}

struct PathRow: View {
    let label: String
    @Binding var path: String
    let browse: () -> Void

    var body: some View {
        LabeledContent(label) {
            HStack {
                TextField(label, text: $path, prompt: Text("Choose or enter a path"))
                    .labelsHidden()
                Button("Browse…", action: browse)
            }
        }
    }
}

struct GameEditor: View {
    @Environment(\.dismiss) private var dismiss
    let base: String
    let save: (Game) throws -> Void
    @State var game: Game
    @State private var error: String?

    init(base: String, save: @escaping (Game) throws -> Void, game: Game) {
        self.base = base
        self.save = save
        _game = State(initialValue: game)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Game Profile").font(.title2.bold())
            Form {
                TextField("Game name", text: $game.title)
                PathRow(label: "C: folder", path: $game.driveC) {
                    if let path = Deck.choose(directory: true, start: game.driveC.isEmpty ? base : game.driveC) {
                        game.driveC = path
                    }
                }
                PathRow(label: "Game executable", path: $game.executable) {
                    if let path = Deck.choose(directory: false, start: game.driveC) {
                        game.executable = path
                        game.dosAlias = ""
                        if game.title.isEmpty {
                            game.title = URL(fileURLWithPath: path).deletingPathExtension().lastPathComponent
                        }
                    }
                }
                Group {
                TextField("DOS path override", text: $game.dosAlias, prompt: Text("Optional 8.3 path"))
                TextField("Launch arguments", text: Binding(
                    get: { game.launchArguments ?? "" },
                    set: { game.launchArguments = $0.isEmpty ? nil : $0 }
                ), prompt: Text("Optional, e.g. /cdoff"))
                Text("Enter only what comes after the executable name.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                }
                PathRow(label: "D: folder", path: $game.driveD) {
                    if let path = Deck.choose(directory: true, start: game.driveD.isEmpty ? base : game.driveD) {
                        game.driveD = path
                    }
                }
                Toggle("Mount D: as CD-ROM", isOn: $game.cdrom).disabled(game.driveD.isEmpty)
                Picker("Display", selection: $game.fullscreen) {
                    Text("Windowed").tag(false)
                    Text("Fullscreen").tag(true)
                }
                .pickerStyle(.segmented)
                Picker("CPU cycles", selection: $game.cycles) {
                    Text("Auto").tag("auto")
                    Text("Maximum").tag("max")
                    Text("3,000").tag("fixed 3000")
                    Text("10,000").tag("fixed 10000")
                    Text("30,000").tag("fixed 30000")
                }
                Toggle("Enable D-pad / hat mapping (FCS mode)", isOn: $game.useDPad)
                Toggle("Close DOSBox after the game exits", isOn: $game.closeOnExit)
            }
            .formStyle(.grouped)

            if let error = error {
                Text(error).foregroundStyle(.red).fixedSize(horizontal: false, vertical: true)
            }
            HStack {
                Spacer()
                Button("Cancel") { dismiss() }.keyboardShortcut(.cancelAction)
                Button("Save Game") {
                    do {
                        game.title = game.title.trimmingCharacters(in: .whitespacesAndNewlines)
                        guard !game.title.isEmpty else { throw LaunchError("Enter a game name.") }
                        _ = try Deck.configuration(game, mapping: false)
                        try save(game)
                        dismiss()
                    } catch {
                        self.error = error.localizedDescription
                    }
                }
                .keyboardShortcut(.defaultAction)
            }
        }
        .padding(24)
        .frame(width: 680)
    }
}

struct Setup: View {
    @Environment(\.dismiss) private var dismiss
    @State var engine: String
    @State var base: String
    let save: (String, String) throws -> Void
    @State private var error: String?

    init(engine: String, base: String, save: @escaping (String, String) throws -> Void) {
        _engine = State(initialValue: engine)
        _base = State(initialValue: base)
        self.save = save
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("DOSBox Setup").font(.title2.bold())
            Form {
                PathRow(label: "DOSBox app or executable", path: $engine) {
                    if let path = Deck.choose(directory: false, start: "/Applications", engine: true) {
                        engine = path
                    }
                }
                PathRow(label: "Default games folder", path: $base) {
                    if let path = Deck.choose(directory: true, start: base) { base = path }
                }
            }
            if let error = error { Text(error).foregroundStyle(.red) }
            HStack {
                Spacer()
                Button("Cancel") { dismiss() }.keyboardShortcut(.cancelAction)
                Button("Save Setup") {
                    do {
                        _ = try Deck.engineURL(engine)
                        if !base.isEmpty { _ = try Deck.folderURL(base, name: "the games folder") }
                        try save(engine, base)
                        dismiss()
                    } catch {
                        self.error = error.localizedDescription
                    }
                }
                .keyboardShortcut(.defaultAction)
            }
        }
        .padding(24)
        .frame(width: 660)
    }
}

struct LibraryView: View {
    @StateObject private var deck = Deck()
    @State private var selection: UUID?
    @State private var editing: Game?
    @State private var showSetup = false
    @State private var showMapping = false
    @State private var showRemove = false

    var games: [Game] {
        deck.library.games.sorted { first, second in
            if deck.library.recentFirst, first.lastPlayed != second.lastPlayed {
                return (first.lastPlayed ?? .distantPast) > (second.lastPlayed ?? .distantPast)
            }
            return first.title.localizedStandardCompare(second.title) == .orderedAscending
        }
    }

    var selected: Game? { games.first { $0.id == selection } }

    func attempt(_ action: () throws -> Void) {
        do { try action() } catch { deck.message = error.localizedDescription }
    }

    var body: some View {
        HSplitView {
            VStack(alignment: .leading, spacing: 0) {
                Text("Games").font(.headline).padding(14)
                List(games, selection: $selection) { game in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(game.title).font(.headline)
                        Text(game.lastPlayed.map { $0.formatted(date: .abbreviated, time: .shortened) } ?? "Never played")
                            .font(.caption).foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 5)
                    .tag(game.id)
                }
                Toggle("Recently played first", isOn: Binding(
                    get: { deck.library.recentFirst },
                    set: { value in attempt { try deck.update { $0.recentFirst = value } } }
                ))
                .padding(14)
            }
            .frame(minWidth: 225, idealWidth: 260, maxWidth: 345)
            VStack(alignment: .leading, spacing: 16) {
                if let game = selected {
                    Text(game.title).font(.largeTitle.bold()).textSelection(.enabled)
                    Text("\(game.fullscreen ? "Fullscreen" : "Windowed")  •  \(game.seconds / 60) min played")
                        .foregroundStyle(.secondary)
                    Divider()
                    LabeledContent("Mounted as C:") {
                        Text(game.driveC).textSelection(.enabled)
                    }
                    LabeledContent("Executable") {
                        Text(URL(fileURLWithPath: game.executable).lastPathComponent).textSelection(.enabled)
                    }
                    if let args = game.launchArguments?.trimmingCharacters(in: .whitespaces), !args.isEmpty {
                        LabeledContent("Launch arguments") {
                            Text(args).font(.system(.body, design: .monospaced)).textSelection(.enabled)
                        }
                    }
                    if !game.driveD.isEmpty {
                        LabeledContent(game.cdrom ? "D: CD-ROM" : "Mounted as D:") {
                            Text(game.driveD).textSelection(.enabled)
                        }
                    }
                    HStack {
                        Button("Play") { attempt { try deck.run(game, mapping: false) } }
                            .buttonStyle(.borderedProminent)
                            .disabled(deck.active != nil)
                        Button("Map Gamepad…") { showMapping = true }
                            .disabled(deck.active != nil)
                        Button("Edit") { editing = game }
                            .disabled(deck.active == game.id)
                        Button("Remove…") { showRemove = true }
                            .disabled(deck.active == game.id)
                    }
                    if deck.active != nil {
                        Text("DOSBox is open.").font(.callout).foregroundStyle(.secondary)
                    }
                } else {
                    Text("DOSDeck").font(.largeTitle.bold())
                    Text("Choose DOSBox in Setup, then add your first game.").foregroundStyle(.secondary)
                }
                Spacer()
            }
            .frame(minWidth: 440, maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .padding(24)
        }
        .frame(minWidth: 750, minHeight: 475)
        .toolbar {
            Button { editing = Game() } label: { Label("Add Game", systemImage: "plus") }
            Button { showSetup = true } label: { Label("Setup", systemImage: "gearshape") }
        }
        .sheet(item: $editing) { game in
            GameEditor(base: deck.library.base, save: { updated in
                try deck.update { library in
                    if let index = library.games.firstIndex(where: { $0.id == updated.id }) {
                        library.games[index] = updated
                    } else {
                        library.games.append(updated)
                    }
                }
                selection = updated.id
            }, game: game)
        }
        .sheet(isPresented: $showSetup) {
            Setup(engine: deck.library.engine, base: deck.library.base) { engine, base in
                try deck.update {
                    $0.engine = engine
                    $0.base = base
                }
            }
        }
        .alert("Gamepad Mapping", isPresented: $showMapping) {
            Button("Open Mapper") {
                if let game = selected { attempt { try deck.run(game, mapping: true) } }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Connect your controller first. In DOSBox, click the keyboard key you want to trigger, click Add, then press the controller button or direction. Click Save, then Exit. Close the DOSBox window before pressing Play.")
        }
        .confirmationDialog("Remove this game from the list?", isPresented: $showRemove) {
            Button("Remove Game", role: .destructive) {
                if let game = selected {
                    attempt { try deck.update { $0.games.removeAll { $0.id == game.id } } }
                }
            }
        }
        .alert("DOSDeck", isPresented: Binding(
            get: { deck.message != nil },
            set: { if !$0 { deck.message = nil } }
        )) {
            Button("OK") { deck.message = nil }
        } message: {
            Text(deck.message ?? "")
        }
    }
}

@main
struct DOSDeckApp: App {
    var body: some Scene {
        Window("DOSDeck", id: "library") { LibraryView() }
    }
}
