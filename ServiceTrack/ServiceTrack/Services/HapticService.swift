import UIKit
import SwiftUI

/// Centralized haptic patterns so every interaction feels consistent.
///
/// Respects Reduce Motion: if the user has Reduce Motion enabled we still
/// emit haptics (they're an accessibility channel, not a motion one), but
/// the calling view is responsible for replacing visual animations.
@MainActor
enum HapticService {
    static func taskCompleted() {
        let g = UIImpactFeedbackGenerator(style: .medium)
        g.prepare()
        g.impactOccurred()
    }

    static func taskAssigned() {
        let g = UINotificationFeedbackGenerator()
        g.prepare()
        g.notificationOccurred(.success)
    }

    static func allRingsClosed() {
        let g = UINotificationFeedbackGenerator()
        g.prepare()
        g.notificationOccurred(.success)
    }

    static func swipeAction() {
        let g = UIImpactFeedbackGenerator(style: .light)
        g.prepare()
        g.impactOccurred()
    }

    static func selection() {
        let g = UISelectionFeedbackGenerator()
        g.prepare()
        g.selectionChanged()
    }

    static func warning() {
        let g = UINotificationFeedbackGenerator()
        g.prepare()
        g.notificationOccurred(.warning)
    }
}
