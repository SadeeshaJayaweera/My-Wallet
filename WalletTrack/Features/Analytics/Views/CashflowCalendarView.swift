import SwiftUI

/// Monthly cashflow calendar view showing daily income/expense indicators.
public struct CashflowCalendarView: View {
    @State private var selectedDate = Date()

    public init() {}

    public var body: some View {
        List {
            Section("Monthly Cashflow") {
                DatePicker(
                    "Select Date",
                    selection: $selectedDate,
                    displayedComponents: [.date]
                )
                .datePickerStyle(.graphical)
            }

            Section("Selected Day") {
                HStack {
                    Text(selectedDate, style: .date)
                        .font(TypographyTokens.headline)
                    Spacer()
                    Text("Tap any day to inspect")
                        .font(TypographyTokens.caption)
                        .foregroundStyle(ColorTokens.textSecondary)
                }
            }
        }
        .navigationTitle("Cashflow Calendar")
    }
}

#Preview {
    NavigationStack {
        CashflowCalendarView()
    }
}
