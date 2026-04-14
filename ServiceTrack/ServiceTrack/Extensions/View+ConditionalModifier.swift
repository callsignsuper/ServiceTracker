import SwiftUI

extension View {
    /// Apply a modifier conditionally.
    @ViewBuilder
    func applyIf<Content: View>(_ condition: Bool, @ViewBuilder transform: (Self) -> Content) -> some View {
        if condition {
            transform(self)
        } else {
            self
        }
    }
}
