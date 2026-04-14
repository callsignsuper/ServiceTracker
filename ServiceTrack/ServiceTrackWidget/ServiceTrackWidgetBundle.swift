import WidgetKit
import SwiftUI

@main
struct ServiceTrackWidgetBundle: WidgetBundle {
    var body: some Widget {
        NextTaskWidget()
        HouseholdRingsWidget()
    }
}
