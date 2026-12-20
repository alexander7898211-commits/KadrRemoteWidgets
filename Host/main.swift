import UIKit
import WidgetKit
import AppIntents
let widgetBuild = Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String
if let widgetBuild, UserDefaults.standard.string(forKey: "widgetBuild") != widgetBuild {
    WidgetCenter.shared.reloadAllTimelines()
    UserDefaults.standard.set(widgetBuild, forKey: "widgetBuild")
}
exit(KadrStart(CommandLine.argc, CommandLine.unsafeArgv))
