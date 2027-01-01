import XCTest

final class RemoteTests: XCTestCase {
    let app = XCUIApplication()
    let remote = XCUIRemote.shared

    func capture(_ name: String) {
        Thread.sleep(forTimeInterval: 0.8)
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    func testFlight() {
        continueAfterFailure = false
        app.launchEnvironment["UITEST_PRESET"] = "Cruise"
        app.launchEnvironment["UITEST_TIMER"] = "fast"
        app.launch()
        XCTAssertTrue(app.buttons["flight"].waitForExistence(timeout: 10))
        remote.press(.select)
        let preset = app.buttons["Flight preset"]
        XCTAssertTrue(preset.waitForExistence(timeout: 4))
        capture("01-Flight-controls")
        XCTAssertEqual(preset.value as? String, "Cruise")
        for (index, name) in ["Drift", "Pulse", "Flare", "Frost", "Cruise"].enumerated() {
            remote.press(.right)
            capture("0\(index + 2)-\(name)-controls")
            XCTAssertEqual(preset.value as? String, name)
            remote.press(.menu)
            XCTAssertTrue(app.buttons["flight"].waitForExistence(timeout: 4))
            capture("0\(index + 2)-\(name)")
            remote.press(.select)
            XCTAssertTrue(preset.waitForExistence(timeout: 4))
        }
        for (label, value) in [("Color", "Nebula"), ("Speed", "1.25×"), ("Star density", "105%"),
                                ("Glow", "110%"), ("Brightness", "95%"),
                                 ("Frame rate", "Cinematic 24 fps"), ("Sleep timer", "15 min")] {
            remote.press(.down)
            XCTAssertTrue(app.buttons[label].hasFocus, "Focus should move exactly one row")
            if label == "Frame rate" {
                XCTAssertEqual(app.buttons[label].value as? String, "Smooth 60 fps")
            }
            remote.press(label == "Brightness" ? .left : .right)
            if label == "Frame rate" {
                XCTAssertEqual(app.buttons[label].value as? String, "Cinematic 24 fps")
                let cinematic = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
                cinematic.name = "Cinematic"
                cinematic.lifetime = .keepAlways
                add(cinematic)
                remote.press(.left)
                XCTAssertEqual(app.buttons[label].value as? String, "Smooth 60 fps")
                remote.press(.right)
            }
            capture("Detail-\(label)")
            XCTAssertEqual(app.buttons[label].value as? String, value)
        }
        Thread.sleep(forTimeInterval: 5)
        capture("Timer-finished")
        XCTAssertFalse(preset.exists)
        remote.press(.select)
        capture("After-wake")
        remote.press(.playPause)
        capture("Paused")
        XCTAssertTrue(app.staticTexts.containing(NSPredicate(format: "label CONTAINS 'Paused'")).firstMatch.exists)
        remote.press(.playPause)
        app.terminate()
        app.launchEnvironment = [:]
        app.launch()
        XCTAssertTrue(app.buttons["flight"].waitForExistence(timeout: 8))
        remote.press(.select)
        XCTAssertTrue(preset.waitForExistence(timeout: 4))
        XCTAssertEqual(app.buttons["Speed"].value as? String, "1.25×")
        XCTAssertEqual(app.buttons["Sleep timer"].value as? String, "Off")
        XCTAssertEqual(app.buttons["Frame rate"].value as? String, "Cinematic 24 fps")
        remote.press(.right)
        XCTAssertEqual(app.buttons["Frame rate"].value as? String, "Cinematic 24 fps")
        remote.press(.menu)
        capture("Restored-Cruise")
    }
}
