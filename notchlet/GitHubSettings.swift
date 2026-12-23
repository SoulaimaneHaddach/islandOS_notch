import SwiftUI

enum SongNeighbor: String {
    case focus
    case gitHub

    static let key = "songNeighbor"

    static var saved: SongNeighbor {
        UserDefaults.standard.string(forKey: key).flatMap(SongNeighbor.init(rawValue:)) ?? .focus
    }
}

struct GitHubSettings: View {
    @AppStorage(GitHubName.key) private var name = ""
    @AppStorage(SongNeighbor.key) private var neighbor = SongNeighbor.focus
    @State private var draft = GitHubName.saved
    @FocusState private var isTyping: Bool

    var body: some View {
        Section("GitHub") {
            TextField("Username", text: $draft, prompt: Text("Not set"))
                .focused($isTyping)
                .onSubmit(save)
                .onChange(of: isTyping) {
                    if !isTyping { save() }
                }
            Picker("Next to the song", selection: $neighbor) {
                Text("Focus timer").tag(SongNeighbor.focus)
                Text("GitHub squares").tag(SongNeighbor.gitHub)
            }
            .disabled(name.isEmpty)
        }
    }

    private func save() {
        draft = GitHubName.clean(draft)
        name = draft
    }
}
