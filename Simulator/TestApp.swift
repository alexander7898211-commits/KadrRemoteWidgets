import SwiftUI
import WidgetKit

// Standalone simulator host. No private framework or device settings.
@main
struct TestApp: App {
    var body: some Scene {
        WindowGroup {
            Text("Widget test").onAppear { WidgetCenter.shared.reloadAllTimelines() }
        }
    }
}
