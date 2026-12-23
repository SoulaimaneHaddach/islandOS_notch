import Foundation

enum MeetingLink {
    private static let services = [
        (host: "zoom.us", paths: ["/j/", "/my/", "/w/"]),
        (host: "meet.google.com", paths: ["/"]),
        (host: "teams.microsoft.com", paths: ["/meetup-join/", "/meet/"]),
        (host: "teams.live.com", paths: ["/meet/"]),
        (host: "webex.com", paths: ["/meet/", "/j.php", "/joinservice/"]),
        (host: "facetime.apple.com", paths: ["/join"])
    ]

    static func find(in texts: [String?]) -> URL? {
        for text in texts.compactMap({ $0 }) {
            for match in text.matches(of: #/https://[^\s<>"']+/#) {
                let link = String(match.output).trimmingCharacters(in: CharacterSet(charactersIn: ".,;)]"))
                if let url = URL(string: link), isMeeting(url) { return url }
            }
        }
        return nil
    }

    private static func isMeeting(_ url: URL) -> Bool {
        guard let host = url.host()?.lowercased() else { return false }
        return services.contains { service in
            let isSameHost = host == service.host || host.hasSuffix("." + service.host)
            return isSameHost && service.paths.contains { url.path().contains($0) }
        }
    }
}
