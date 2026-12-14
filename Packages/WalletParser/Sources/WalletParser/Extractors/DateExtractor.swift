import Foundation

/// Extracts transaction dates from SMS text, falling back to message received time.
public struct DateExtractor: Sendable {
    private static let isoRegex: NSRegularExpression? = try? NSRegularExpression(
        pattern: #"\b(\d{4})-(\d{2})-(\d{2})\b"#
    )

    private static let dmyRegex: NSRegularExpression? = try? NSRegularExpression(
        pattern: #"\b(\d{2})[/\-](\d{2})[/\-](\d{2,4})\b"#
    )

    private let timeZone: TimeZone

    /// Creates a date extractor using the given time zone (defaults to `Asia/Colombo`).
    public init(timeZone: TimeZone = TimeZone(identifier: "Asia/Colombo") ?? .current) {
        self.timeZone = timeZone
    }

    /// Extracts a date from normalized text or falls back to `receivedAt`.
    public func extractDate(from text: String, fallback receivedAt: Date) -> Date {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone

        let nsRange = NSRange(text.startIndex ..< text.endIndex, in: text)

        if let date = parseISO(from: text, range: nsRange, calendar: calendar) {
            return date
        }
        if let date = parseDMY(from: text, range: nsRange, calendar: calendar) {
            return date
        }
        return receivedAt
    }

    private func parseISO(from text: String, range: NSRange, calendar: Calendar) -> Date? {
        guard let iso = Self.isoRegex?.firstMatch(in: text, range: range),
              let yRange = Range(iso.range(at: 1), in: text),
              let mRange = Range(iso.range(at: 2), in: text),
              let dRange = Range(iso.range(at: 3), in: text),
              let year = Int(text[yRange]),
              let month = Int(text[mRange]),
              let day = Int(text[dRange])
        else {
            return nil
        }
        return buildDate(year: year, month: month, day: day, calendar: calendar)
    }

    private func parseDMY(from text: String, range: NSRange, calendar: Calendar) -> Date? {
        guard let dmy = Self.dmyRegex?.firstMatch(in: text, range: range),
              let dRange = Range(dmy.range(at: 1), in: text),
              let mRange = Range(dmy.range(at: 2), in: text),
              let yRange = Range(dmy.range(at: 3), in: text),
              let day = Int(text[dRange]),
              let month = Int(text[mRange]),
              var year = Int(text[yRange])
        else {
            return nil
        }
        if year < 100 { year += 2000 }
        return buildDate(year: year, month: month, day: day, calendar: calendar)
    }

    private func buildDate(year: Int, month: Int, day: Int, calendar: Calendar) -> Date? {
        guard (1 ... 12).contains(month), (1 ... 31).contains(day) else { return nil }
        var components = DateComponents()
        components.year = year
        components.month = month
        components.day = day
        components.hour = 12
        return calendar.date(from: components)
    }
}
