import Foundation

/// Extracts monetary amounts and currencies from normalized SMS text.
public struct AmountExtractor: Sendable {
    private let defaultRsCurrency: ParserCurrencyCode

    private static let symbolToCode: [String: String] = [
        "₹": "INR",
        "$": "USD",
        "€": "EUR",
        "£": "GBP"
    ]

    private static let prefixRegex: NSRegularExpression? = try? NSRegularExpression(
        pattern: #"(?i)\b(LKR|USD|INR|EUR|GBP|AUD|SGD|AED|RS\.?/?-?)\s*([0-9][0-9,\.]*)"#
    )

    private static let symbolRegex: NSRegularExpression? = try? NSRegularExpression(
        pattern: #"([₹$€£])\s*([0-9][0-9,\.]*)"#
    )

    private static let suffixRegex: NSRegularExpression? = try? NSRegularExpression(
        pattern: #"(?i)([0-9][0-9,\.]*)\s*\b(LKR|USD|INR|EUR|GBP|AUD|SGD|AED)\b"#
    )

    /// Creates an amount extractor with a default currency for ambiguous `Rs` prefixes.
    public init(defaultRsCurrency: ParserCurrencyCode? = nil) {
        self.defaultRsCurrency = defaultRsCurrency ?? ParserCurrencyCode.fallbackLKR
    }

    /// Extracts the primary transaction amount from normalized text.
    public func extractPrimaryAmount(from text: String) -> ParsedField<ParserMoney>? {
        let candidates = extractAllAmounts(from: text)
        return candidates.first
    }

    /// Extracts all valid monetary amounts in order of appearance.
    public func extractAllAmounts(from text: String) -> [ParsedField<ParserMoney>] {
        var results: [ParsedField<ParserMoney>] = []
        let nsRange = NSRange(text.startIndex ..< text.endIndex, in: text)

        if let regex = Self.prefixRegex {
            for match in regex.matches(in: text, range: nsRange) {
                if let field = buildField(from: match, in: text, currencyGroup: 1, numberGroup: 2) {
                    results.append(field)
                }
            }
        }

        if results.isEmpty, let regex = Self.symbolRegex {
            for match in regex.matches(in: text, range: nsRange) {
                if let field = buildField(from: match, in: text, currencyGroup: 1, numberGroup: 2) {
                    results.append(field)
                }
            }
        }

        if results.isEmpty, let regex = Self.suffixRegex {
            for match in regex.matches(in: text, range: nsRange) {
                if let field = buildField(from: match, in: text, currencyGroup: 2, numberGroup: 1) {
                    results.append(field)
                }
            }
        }

        return results
    }

    private func buildField(
        from match: NSTextCheckingResult,
        in text: String,
        currencyGroup: Int,
        numberGroup: Int
    ) -> ParsedField<ParserMoney>? {
        guard let currRange = Range(match.range(at: currencyGroup), in: text),
              let numRange = Range(match.range(at: numberGroup), in: text)
        else {
            return nil
        }

        let rawCurrency = String(text[currRange])
        let rawNumber = String(text[numRange])

        guard let currency = resolveCurrency(rawCurrency),
              let decimal = parseDecimal(rawNumber),
              decimal > 0,
              decimal <= 1_000_000_000
        else {
            return nil
        }

        let money = ParserMoney(amount: decimal, currency: currency)
        return ParsedField(
            value: money,
            location: match.range.location,
            length: match.range.length
        )
    }

    private func resolveCurrency(_ raw: String) -> ParserCurrencyCode? {
        if let mapped = Self.symbolToCode[raw] {
            return try? ParserCurrencyCode(mapped)
        }
        let upper = raw.uppercased()
        if upper.hasPrefix("RS") {
            return defaultRsCurrency
        }
        return try? ParserCurrencyCode(upper)
    }

    /// Parses standard (`1,250.00`), lakh (`1,25,000.00`), and European (`1.250,00`) numbers.
    public func parseDecimal(_ raw: String) -> Decimal? {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }

        let hasComma = trimmed.contains(",")
        let hasDot = trimmed.contains(".")

        let normalized: String
        if hasComma, hasDot {
            let lastComma = trimmed.lastIndex(of: ",")
            let lastDot = trimmed.lastIndex(of: ".")
            if let lastComma, let lastDot, lastComma > lastDot {
                // European: 1.250,00
                normalized = trimmed
                    .replacingOccurrences(of: ".", with: "")
                    .replacingOccurrences(of: ",", with: ".")
            } else {
                // Standard / Lakh: 1,250.00 or 1,25,000.00
                normalized = trimmed.replacingOccurrences(of: ",", with: "")
            }
        } else if hasComma {
            let parts = trimmed.split(separator: ",")
            if parts.count == 2, parts[1].count == 2 {
                normalized = trimmed.replacingOccurrences(of: ",", with: ".")
            } else {
                normalized = trimmed.replacingOccurrences(of: ",", with: "")
            }
        } else {
            normalized = trimmed
        }

        return Decimal(string: normalized, locale: Locale(identifier: "en_US_POSIX"))
    }
}

private extension ParserCurrencyCode {
    static var fallbackLKR: ParserCurrencyCode {
        // Safe literal fallback; "LKR" is always a valid 3-letter ASCII code.
        (try? ParserCurrencyCode("LKR")) ?? ParserCurrencyCode.unsafeDefault
    }

    static var unsafeDefault: ParserCurrencyCode {
        // Unreachable for "LKR", provided only to avoid force-unwrap.
        // swiftlint:disable:next force_try
        try! ParserCurrencyCode("LKR")
    }
}
