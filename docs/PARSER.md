# SMS Parsing Engine (`WalletParser`)

`WalletParser` is a pure-Swift Swift Package (`Packages/WalletParser`) with zero UI and zero SwiftData dependencies.

## Pipeline
1. **Normalization** (`MessageNormalizer`): strips zero-width/control characters, folds full-width digits, normalizes smart quotes/dashes, collapses whitespace, and unifies account abbreviations.
2. **Classification** (`MessageClassifier`): filters out OTPs, failed/declined notices, promotional offers, and informational notices while protecting legitimate debit/credit alerts.
3. **Template Matching** (`TemplateRegistry`): matches sender IDs against versioned `BankTemplate` rules with priority ordering and generic fallback.
4. **Field Extraction**:
   - `AmountExtractor`: standard, Indian lakh (`1,25,000.00`), European (`1.250,00`), prefix/suffix, symbols (`₹`, `$`, `€`, `£`), and `Rs`/`Rs.`/`Rs/-`.
   - `DirectionDetector`: debit, credit, or unknown.
   - `AccountHintExtractor`: masked last-4 digits only (`XXXX1234` -> `1234`).
   - `BalanceExtractor`: available/closing balance.
   - `MerchantExtractor`: cleaned merchant name + alias table (`AMZN` -> `Amazon`).
   - `ReferenceExtractor`: Ref, RRN, UTR, Txn ID.
   - `DateExtractor`: ISO `yyyy-MM-dd`, `dd/MM/yyyy`, or fallback to `receivedAt`.
5. **Confidence Scoring** (`ConfidenceScorer`): weighted score in `0.0...1.0` (`>= 0.80` auto-accept).
6. **Privacy** (`ParserLogger`): redacts all raw message bodies.
