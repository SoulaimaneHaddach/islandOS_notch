import Foundation

struct IslandMessage: Equatable {
    let text: String
    let isSuccess: Bool

    init?(url: URL) {
        guard url.scheme == "notchlet",
              let result = url.host(),
              ["done", "failed"].contains(result) else { return nil }
        let items = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems ?? []
        let sentText = items.first { $0.name == "text" }?.value ?? ""
        isSuccess = result == "done"
        text = sentText.isEmpty ? (isSuccess ? "Done" : "Failed") : String(sentText.prefix(80))
    }
}
