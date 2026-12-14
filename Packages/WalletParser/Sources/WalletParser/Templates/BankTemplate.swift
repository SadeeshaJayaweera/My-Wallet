import Foundation

/// Versioned bank SMS template for sender-aware matching.
public struct BankTemplate: Codable, Sendable, Equatable {
    /// Unique template identifier.
    public let id: String
    /// Schema version.
    public let version: Int
    /// Case-insensitive regex pattern matching sender IDs (e.g. `^COMBANK$`).
    public let senderPattern: String
    /// Priority (higher wins).
    public let priority: Int
    /// Optional default currency code for ambiguous `Rs` amounts.
    public let defaultCurrency: String?

    /// Creates a bank template.
    public init(
        id: String,
        version: Int = 1,
        senderPattern: String,
        priority: Int = 10,
        defaultCurrency: String? = nil
    ) {
        self.id = id
        self.version = version
        self.senderPattern = senderPattern
        self.priority = priority
        self.defaultCurrency = defaultCurrency
    }
}

/// Registry of bank templates with priority-ordered sender matching and generic fallback.
public struct TemplateRegistry: Sendable {
    private let templates: [BankTemplate]

    /// Built-in sample templates for common Sri Lankan / international bank SMS styles.
    public static let builtInTemplates: [BankTemplate] = [
        BankTemplate(
            id: "template-a-bank-debit-credit",
            senderPattern: "(?i)(combank|sampath|hnb|boc|seylan|ntb)",
            priority: 100,
            defaultCurrency: "LKR"
        ),
        BankTemplate(
            id: "template-b-card-purchase",
            senderPattern: "(?i)(visa|mastercard|amex|card)",
            priority: 80,
            defaultCurrency: "LKR"
        ),
        BankTemplate(
            id: "template-c-wallet-transfer",
            senderPattern: "(?i)(frimi|genie|ezcash|mcash|wallet)",
            priority: 70,
            defaultCurrency: "LKR"
        )
    ]

    /// Creates a registry sorted by descending priority.
    public init(templates: [BankTemplate] = TemplateRegistry.builtInTemplates) {
        self.templates = templates.sorted { $0.priority > $1.priority }
    }

    /// Loads templates from JSON data, validating non-empty IDs and valid regexes.
    public static func load(from jsonData: Data) throws -> TemplateRegistry {
        let decoded = try JSONDecoder().decode([BankTemplate].self, from: jsonData)
        for template in decoded {
            guard !template.id.isEmpty else {
                throw ParserError.invalidTemplateSchema("Template id must not be empty.")
            }
            _ = try NSRegularExpression(pattern: template.senderPattern)
        }
        return TemplateRegistry(templates: decoded)
    }

    /// Matches the highest-priority template for a given sender ID, or `nil` for generic fallback.
    public func matchTemplate(sender: String?) -> BankTemplate? {
        guard let sender, !sender.isEmpty else { return nil }
        let nsRange = NSRange(sender.startIndex ..< sender.endIndex, in: sender)
        return templates.first { template in
            guard let regex = try? NSRegularExpression(pattern: template.senderPattern) else {
                return false
            }
            return regex.firstMatch(in: sender, range: nsRange) != nil
        }
    }
}
