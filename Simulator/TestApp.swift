import SwiftUI
import WidgetKit

// Standalone simulator host. No private framework or device settings.
@main
struct TestApp: App {
    @AppStorage("testKey") var testKey = 0
    var body: some Scene {
        WindowGroup {
            VStack {
                Text("Widget test")
                Text("Test key " + String(testKey))
            }.onAppear { WidgetCenter.shared.reloadAllTimelines() }
        }
    }
}
