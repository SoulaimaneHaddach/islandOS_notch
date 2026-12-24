import Foundation

enum GitHubName {
    static let key = "gitHubName"

    static var saved: String {
        UserDefaults.standard.string(forKey: key) ?? ""
    }

    static func clean(_ text: String) -> String {
        let name = text.components(separatedBy: "github.com/").last ?? text
        let start = name.drop { $0 == "@" || $0.isWhitespace }
        return String(start.prefix { $0.isASCII && ($0.isLetter || $0.isNumber || $0 == "-") }.prefix(39))
    }
}
