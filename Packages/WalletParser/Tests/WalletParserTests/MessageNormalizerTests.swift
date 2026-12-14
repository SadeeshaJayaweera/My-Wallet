import Testing
@testable import WalletParser

@Suite("MessageNormalizer Tests")
struct MessageNormalizerTests {
    private let normalizer = MessageNormalizer()

    @Test("Collapses whitespace, newlines, and strips zero-width characters")
    func whitespaceAndZeroWidth() {
        let raw = "LKR\u{200B}  1,250.00\n\ndebited\tfrom   A/C 1234"
        let output = normalizer.normalize(raw)
        #expect(output.text == "LKR 1,250.00 debited from Acct 1234")
        #expect(output.lowercased == "lkr 1,250.00 debited from acct 1234")
    }

    @Test("Folds full-width digits and normalizes smart quotes and dashes")
    func fullWidthAndPunctuation() {
        let raw = "Rs. \u{FF11},\u{FF15}\u{FF10}\u{FF10}.00 \u{2013} \u{201C}Cafe\u{2019}s\u{201D}"
        let output = normalizer.normalize(raw)
        #expect(output.text == "Rs. 1,500.00 - \"Cafe's\"")
    }
}
