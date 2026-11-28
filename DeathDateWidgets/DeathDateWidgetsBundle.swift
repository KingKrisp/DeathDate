import WidgetKit
import SwiftUI

@main
struct DeathDateWidgetsBundle: WidgetBundle {
    var body: some Widget {
        LifeCountdownWidget()
        LifeProgressWidget()
        YearInDaysWidget()
    }
}
