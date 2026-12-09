import Testing
import WalletCore

@Test
func moduleVersionIsNonEmpty() {
    #expect(!WalletCoreInfo.moduleVersion.isEmpty)
}
