import SwiftUI

/// A single animated ring.
struct RingView: View {
    let progress: Double      // 0...1
    let color: Color
    let lineWidth: CGFloat
    var pulseWhenIncomplete: Bool = true

    @State private var animatedProgress: Double = 0
    @State private var isPulsing: Bool = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            Circle()
                .stroke(color.opacity(0.15), lineWidth: lineWidth)

            Circle()
                .trim(from: 0, to: animatedProgress)
                .stroke(
                    color,
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .animation(reduceMotion ? .easeInOut(duration: 0.3) : .easeInOut(duration: 1.0), value: animatedProgress)
        }
        .scaleEffect(isPulsing && pulseWhenIncomplete && progress < 0.999 ? 1.015 : 1.0)
        .animation(reduceMotion ? nil : .easeInOut(duration: 1.6).repeatForever(autoreverses: true), value: isPulsing)
        .onAppear {
            animatedProgress = progress
            if !reduceMotion {
                isPulsing = true
            }
        }
        .onChange(of: progress) { _, newValue in
            animatedProgress = newValue
        }
    }
}

#Preview {
    RingView(progress: 0.7, color: .healthGreen, lineWidth: 12)
        .frame(width: 200, height: 200)
        .padding()
}
