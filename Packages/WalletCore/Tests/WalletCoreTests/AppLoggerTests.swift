import Testing
import WalletCore

@Suite("AppLogger Tests")
struct AppLoggerTests {
    @Test
    func defaultSubsystemMatchesBundleIdentifier() {
        #expect(AppLogger.defaultSubsystem == "com.sadeeshajayaweera.wallettrack")
    }

    @Test
    func initializesWithAllLogCategories() {
        for category in LogCategory.allCases {
            let logger = AppLogger(category: category)
            #expect(logger.category == category)
            #expect(logger.subsystem == AppLogger.defaultSubsystem)
            logger.debug("debug probe")
            logger.info("info probe")
            logger.error("error probe")
        }
    }

    @Test
    func respectsCustomSubsystem() {
        let customSubsystem = "com.example.test"
        let logger = AppLogger(subsystem: customSubsystem, category: .parser)
        #expect(logger.subsystem == customSubsystem)
        #expect(logger.category == .parser)
    }
}
