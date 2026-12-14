import Testing
import WalletCore

@Suite("CurrencySettings Tests")
struct CurrencySettingsTests {
    @Test
    func defaultSettingsUseLKRAndFirstDay() {
        let settings = CurrencySettings.default
        #expect(settings.defaultCurrency == .lkr)
        #expect(settings.localeIdentifier == "en_LK")
        #expect(settings.showDecimals)
        #expect(settings.firstDayOfMonth == 1)
    }

    @Test
    func clampsFirstDayOfMonthToValidRange() {
        #expect(CurrencySettings(firstDayOfMonth: 0).firstDayOfMonth == 1)
        #expect(CurrencySettings(firstDayOfMonth: 31).firstDayOfMonth == 28)
        #expect(CurrencySettings(firstDayOfMonth: 15).firstDayOfMonth == 15)
    }
}
