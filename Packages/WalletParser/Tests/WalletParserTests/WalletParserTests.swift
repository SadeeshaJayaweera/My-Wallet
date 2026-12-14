import Testing
@testable import WalletParser

@Suite("WalletParserModule Tests")
struct WalletParserModuleTests {
    @Test("Module exposes non-empty version")
    func moduleVersion() {
        #expect(!WalletParserModule.version.isEmpty)
    }
}
