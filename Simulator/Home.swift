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
        let items = board.descendants(matching: .any).allElementsBoundByIndex
        for item in items where [.button,.menuItem,.radioButton].contains(item.elementType) {
            print("CHECK: \(item.label) enabled=\(item.isEnabled) \(item.frame)")
        }
        XCTAssertFalse(board.menus.allElementsBoundByIndex.isEmpty && board.buttons.count == 0)
    }
}
