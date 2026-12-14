import Foundation

/// Normalizes raw SMS text into a canonical form for deterministic extraction.
public struct MessageNormalizer: Sendable {
    /// Result of normalizing a raw SMS body.
    public struct Output: Sendable, Equatable {
        /// Canonical normalized text preserving original casing.
        public let text: String
        /// Lowercased copy for case-insensitive keyword matching.
        public let lowercased: String
    }

    public init() {}

    /// Runs the normalization pipeline on a raw message body.
    public func normalize(_ raw: String) -> Output {
        var result = stripZeroWidthAndControl(raw)
        result = foldFullWidthDigits(result)
        result = normalizeQuotesAndDashes(result)
        result = collapseWhitespace(result)
        result = unifyAbbreviations(result)
        return Output(text: result, lowercased: result.lowercased())
    }

    private func stripZeroWidthAndControl(_ input: String) -> String {
        let zeroWidth: Set<Unicode.Scalar> = [
            "\u{200B}", "\u{200C}", "\u{200D}", "\u{FEFF}"
        ]
        var scalars = String.UnicodeScalarView()
        scalars.reserveCapacity(input.unicodeScalars.count)
        for scalar in input.unicodeScalars {
            if zeroWidth.contains(scalar) { continue }
            if CharacterSet.controlCharacters.contains(scalar), scalar != "\n", scalar != "\t" {
                continue
            }
            scalars.append(scalar)
        }
        return String(scalars)
    }

    private func foldFullWidthDigits(_ input: String) -> String {
        var scalars = String.UnicodeScalarView()
        scalars.reserveCapacity(input.unicodeScalars.count)
        for scalar in input.unicodeScalars {
            let isFullWidth = scalar.value >= 0xFF10 && scalar.value <= 0xFF19
            if isFullWidth, let ascii = Unicode.Scalar(scalar.value - 0xFF10 + 0x0030) {
                scalars.append(ascii)
            } else {
                scalars.append(scalar)
            }
        }
        return String(scalars)
    }

    private func normalizeQuotesAndDashes(_ input: String) -> String {
        input
            .replacingOccurrences(of: "\u{2018}", with: "'")
            .replacingOccurrences(of: "\u{2019}", with: "'")
            .replacingOccurrences(of: "\u{201C}", with: "\"")
            .replacingOccurrences(of: "\u{201D}", with: "\"")
            .replacingOccurrences(of: "\u{2013}", with: "-")
            .replacingOccurrences(of: "\u{2014}", with: "-")
    }

    private func collapseWhitespace(_ input: String) -> String {
        input
            .components(separatedBy: .whitespacesAndNewlines)
            .filter { !$0.isEmpty }
            .joined(separator: " ")
    }

    private func unifyAbbreviations(_ input: String) -> String {
        input
            .replacingOccurrences(of: "A/C", with: "Acct")
            .replacingOccurrences(of: "a/c", with: "Acct")
            .replacingOccurrences(of: "Ac ", with: "Acct ")
    }
}
