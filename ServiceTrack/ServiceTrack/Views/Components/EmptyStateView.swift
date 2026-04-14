import SwiftUI

/// Reusable empty state with a subtly breathing SF Symbol + encouraging
/// message + primary action. Used in Feed, Assets, TaskList, etc.
struct EmptyStateView: View {
    let systemImage: String
    let title: String
    let message: String
    var actionTitle: String? = nil
    var action: (() -> Void)? = nil

    @State private var isBreathing = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: 20) {
            Spacer(minLength: 40)

            ZStack {
                Circle()
                    .fill(Color.accentColor.opacity(0.08))
                    .frame(width: 140, height: 140)
                    .scaleEffect(isBreathing ? 1.08 : 1.0)

                Image(systemName: systemImage)
                    .font(.system(size: 54, weight: .regular))
                    .foregroundStyle(Color.accentColor)
                    .scaleEffect(isBreathing ? 1.04 : 1.0)
            }
            .animation(
                reduceMotion ? nil : .easeInOut(duration: 2.4).repeatForever(autoreverses: true),
                value: isBreathing
            )
            .onAppear { isBreathing = true }
            .accessibilityHidden(true)

            VStack(spacing: 8) {
                Text(title)
                    .font(.title3)
                    .fontWeight(.semibold)
                Text(message)
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }

            if let actionTitle, let action {
                WarmthButton(title: actionTitle, systemImage: "plus", action: action)
                    .frame(maxWidth: 260)
                    .padding(.top, 8)
            }

            Spacer(minLength: 40)
        }
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    EmptyStateView(
        systemImage: "house.fill",
        title: "Your household is empty",
        message: "Add your first asset to start tracking what you maintain.",
        actionTitle: "Add First Asset",
        action: {}
    )
}
