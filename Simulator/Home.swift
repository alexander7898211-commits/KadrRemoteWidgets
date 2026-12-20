import XCTest

final class Home: XCTestCase {
    @MainActor func testResize() {
        let app = XCUIApplication()
        app.launch()
        XCTAssertTrue(app.staticTexts["Widget test"].waitForExistence(timeout: 20))
        let board = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        let icon = board.icons["KadrRemoteTV"].firstMatch
        XCUIDevice.shared.press(.home)
        sleep(3)
        for _ in 0..<4 {
            if icon.exists && icon.isHittable { break }
            board.swipeLeft()
            sleep(1)
        }
        func shot(_ name: String) {
            let item = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
            item.name = name
            item.lifetime = .keepAlways
            add(item)
        }
        shot("home")
        guard icon.exists && icon.isHittable else { XCTFail("No host icon"); return }
        icon.press(forDuration: 1.4)
        sleep(2)
        shot("resize-options")
        let labels = ["App icon", "Small widget", "Medium-sized widget", "Large widget", "Extra Large Portrait widget"]
        let items = board.descendants(matching: .any)
        for label in labels {
            let item = items.matching(NSPredicate(format: "label == %@",label)).firstMatch
            guard item.waitForExistence(timeout: 12) else { XCTFail("Missing " + label); return }
            print("CHECK:", label, "enabled",item.isEnabled)
            XCTAssertTrue(item.isEnabled)
        }
        let small = items.matching(NSPredicate(format:"label == %@",labels[1])).firstMatch
        small.tap()
        sleep(5)
        shot("small-widget")
        let plus = items.matching(NSPredicate(format:"label == %@", "Громче")).firstMatch
        guard plus.waitForExistence(timeout: 25) else { XCTFail("Missing volume button"); return }
        plus.tap()
        sleep(4)
        shot("after-volume")
        XCTAssertNotEqual(app.state, .runningForeground)
        print("CHECK: after press", app.state.rawValue)
        app.activate()
        XCTAssertTrue(app.staticTexts["Test key 24"].waitForExistence(timeout: 20))
    }
}
