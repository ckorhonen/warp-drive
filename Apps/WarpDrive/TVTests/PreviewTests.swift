import XCTest

/// A real-time walkthrough for recording the App Store preview with simctl.
final class PreviewTests: XCTestCase {
    func testWalkthrough() throws {
        let app = XCUIApplication()
        let remote = XCUIRemote.shared
        func hold(_ t: Double) { Thread.sleep(forTimeInterval: t) }
        func press(_ key: XCUIRemote.Button, _ t: Double) {
            remote.press(key)
            hold(t)
        }
        app.launchEnvironment["UITEST_PRESET"] = "Cruise"
        app.launch()
        XCTAssertTrue(app.buttons["flight"].waitForExistence(timeout: 8))
        hold(8)
        press(.select, 1.8)
        press(.right, 1.5)
        press(.menu, 3.0)
        press(.select, 0.65)
        press(.right, 1.0)
        press(.menu, 2.5)
        press(.select, 0.55)
        press(.right, 1.0)
        press(.menu, 2.5)
        press(.select, 0.55)
        press(.right, 1.0)
        press(.menu, 2.5)
        press(.select, 0.55)
        press(.right, 1.0)
        press(.menu, 5.5)
    }
}
