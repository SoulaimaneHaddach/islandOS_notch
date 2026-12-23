import Foundation

struct GitHubYear: Equatable {
    let levels: [Int]

    init?(html: String, today: String = Date.now.dayName) {
        var days: [String: Int] = [:]
        for cell in html.components(separatedBy: "<td").dropFirst() {
            let tag = cell.prefix { $0 != ">" }
            guard let day = tag.firstMatch(of: #/data-date="([0-9-]{10})"/#)?.1,
                  let level = tag.firstMatch(of: #/data-level="([0-4])"/#)?.1 else { continue }
            days[String(day)] = Int(level)
        }
        levels = days.filter { $0.key <= today }.sorted { $0.key < $1.key }.map(\.value)
        if levels.isEmpty { return nil }
    }

    var weeks: [[Int]] {
        stride(from: 0, to: levels.count, by: 7).map { Array(levels[$0..<min($0 + 7, levels.count)]) }
    }

    var streak: Int {
        let past = levels.last == 0 ? levels.dropLast() : levels[...]
        return past.reversed().prefix { $0 > 0 }.count
    }

    var activeDays: Int {
        levels.filter { $0 > 0 }.count
    }
}
