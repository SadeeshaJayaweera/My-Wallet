import SwiftUI
import WalletAI

/// Privacy-first AI financial assistant sheet powered by deterministic local tools.
public struct AIAssistantSheet: View {
    @Environment(\.dismiss) private var dismiss

    private let context: DeterministicFinancialContext
    private let orchestrator = AIOrchestrator()

    @State private var prompt = ""
    @State private var messages: [ChatMessage] = []
    @State private var isThinking = false

    private let quickPrompts = [
        "What is my net worth?",
        "How much can I save?",
        "How much debt do I have?",
        "What is my health score?",
        "Monthly summary"
    ]

    public init(context: DeterministicFinancialContext) {
        self.context = context
    }

    public var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                HStack(spacing: SpacingTokens.xs) {
                    Image(systemName: "lock.shield.fill")
                        .foregroundStyle(ColorTokens.income)
                    Text("On-device deterministic mode • No data leaves your iPhone")
                        .font(TypographyTokens.caption)
                        .foregroundStyle(ColorTokens.textSecondary)
                    Spacer()
                }
                .padding(.horizontal, SpacingTokens.md)
                .padding(.vertical, SpacingTokens.xs)
                .background(ColorTokens.surface)

                ScrollView {
                    VStack(alignment: .leading, spacing: SpacingTokens.sm) {
                        if messages.isEmpty {
                            WTEmptyState(
                                systemImage: "sparkles",
                                title: "Ask WalletTrack AI",
                                message: "Every figure comes from verified local calculations."
                            )
                            .padding(.top, SpacingTokens.lg)
                        } else {
                            ForEach(messages) { message in
                                messageBubble(message)
                            }
                        }
                    }
                    .padding(SpacingTokens.md)
                }

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: SpacingTokens.xs) {
                        ForEach(quickPrompts, id: \.self) { suggestion in
                            Button(suggestion) {
                                Task { await send(suggestion) }
                            }
                            .font(TypographyTokens.caption.weight(.medium))
                            .padding(.horizontal, SpacingTokens.sm)
                            .padding(.vertical, SpacingTokens.xs)
                            .background(ColorTokens.surface)
                            .foregroundStyle(ColorTokens.accent)
                            .clipShape(Capsule())
                        }
                    }
                    .padding(.horizontal, SpacingTokens.md)
                    .padding(.vertical, SpacingTokens.xs)
                }

                HStack(spacing: SpacingTokens.xs) {
                    TextField("Ask about your finances...", text: $prompt)
                        .textFieldStyle(.roundedBorder)
                        .submitLabel(.send)
                        .onSubmit {
                            let text = prompt
                            prompt = ""
                            Task { await send(text) }
                        }

                    Button {
                        let text = prompt
                        prompt = ""
                        Task { await send(text) }
                    } label: {
                        Image(systemName: "arrow.up.circle.fill")
                            .font(.title2)
                            .foregroundStyle(ColorTokens.accent)
                    }
                    .frame(
                        minWidth: SpacingTokens.minTapTarget,
                        minHeight: SpacingTokens.minTapTarget
                    )
                    .disabled(
                        prompt.trimmingCharacters(in: .whitespacesAndNewlines)
                            .isEmpty || isThinking
                    )
                    .accessibilityLabel("Send message")
                }
                .padding(.horizontal, SpacingTokens.md)
                .padding(.vertical, SpacingTokens.sm)
                .background(ColorTokens.surface)
            }
            .background(ColorTokens.background)
            .navigationTitle("Assistant")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    private func messageBubble(_ message: ChatMessage) -> some View {
        VStack(alignment: message.isUser ? .trailing : .leading, spacing: SpacingTokens.xxs) {
            if let badge = message.badgeLabel {
                WTBadge(badge, variant: .neutral)
            }
            Text(message.text)
                .font(TypographyTokens.body)
                .foregroundStyle(message.isUser ? .white : ColorTokens.textPrimary)
                .padding(SpacingTokens.sm)
                .background(message.isUser ? ColorTokens.accent : ColorTokens.surface)
                .clipShape(RoundedRectangle(cornerRadius: RadiusTokens.md))
        }
        .frame(maxWidth: .infinity, alignment: message.isUser ? .trailing : .leading)
    }

    private func send(_ rawText: String) async {
        let trimmed = rawText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        messages.append(ChatMessage(text: trimmed, isUser: true, badgeLabel: nil))
        isThinking = true
        defer { isThinking = false }

        do {
            let reply = try await orchestrator.ask(
                trimmed,
                context: context,
                allowCloudAI: false
            )
            let label = switch reply.kind {
            case .recordedFact: "Recorded Fact"
            case .estimate: "Estimate"
            case .hypotheticalScenario: "Scenario"
            }
            messages.append(ChatMessage(text: reply.message, isUser: false, badgeLabel: label))
        } catch {
            messages.append(
                ChatMessage(
                    text: "Could not answer right now: \(error.localizedDescription)",
                    isUser: false,
                    badgeLabel: "Error"
                )
            )
        }
    }
}

private struct ChatMessage: Identifiable {
    let id = UUID()
    let text: String
    let isUser: Bool
    let badgeLabel: String?
}
