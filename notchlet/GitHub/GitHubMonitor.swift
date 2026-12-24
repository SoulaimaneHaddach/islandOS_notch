import Foundation

enum GitHubState: Equatable {
    case off
    case loading
    case ready(GitHubYear)
    case missing
    case offline
}

@MainActor
final class GitHubMonitor {
    private let minutesBetweenLoads = 30.0
    private let onChange: (GitHubState) -> Void
    private var name = ""
    private var nextLoad = Date.distantPast
    private var state = GitHubState.off
    private var task: Task<Void, Never>?

    init(onChange: @escaping (GitHubState) -> Void) {
        self.onChange = onChange
    }

    func update() {
        if name != GitHubName.saved {
            name = GitHubName.saved
            nextLoad = .distantPast
            task?.cancel()
            show(name.isEmpty ? .off : .loading)
        }
        guard !name.isEmpty, nextLoad <= .now else { return }
        nextLoad = .now + minutesBetweenLoads * 60
        task = Task { [weak self, name = name] in
            let result = await GitHubPage.load(name)
            guard !Task.isCancelled else { return }
            self?.loaded(result)
        }
    }

    private func loaded(_ result: GitHubState) {
        if result == .offline {
            nextLoad = .now + 60
            if case .ready = state { return }
        }
        show(result)
    }

    private func show(_ state: GitHubState) {
        self.state = state
        onChange(state)
    }
}

enum GitHubPage {
    private static let session = URLSession(configuration: .ephemeral)

    static func load(_ name: String) async -> GitHubState {
        guard let url = URL(string: "https://github.com/users/\(name)/contributions"),
              let (data, response) = try? await session.data(from: url),
              let response = response as? HTTPURLResponse else { return .offline }
        if response.statusCode == 404 { return .missing }
        guard response.statusCode == 200, let year = GitHubYear(html: String(decoding: data, as: UTF8.self)) else { return .offline }
        return .ready(year)
    }
}
