import XCTest

final class FlowTests: XCTestCase {
  func openReflection(_ app: XCUIApplication) {
    let field = app.descendants(matching: .any)["reflection.narrative"].firstMatch
    let button = app.buttons["Reflect on a moment"]
    XCTAssertTrue(button.waitForExistence(timeout: 20))
    for _ in 0..<3 {
      button.tap()
      if field.waitForExistence(timeout: 10) { return }
    }
    XCTFail("Reflection sheet did not open")
  }

  func testHomeSOSAndProgress() {
    let app = XCUIApplication()
    app.launch()
    XCTAssertTrue(app.buttons["Reflect on a moment"].waitForExistence(timeout: 10))
    app.tabBars.buttons["SOS"].tap()
    XCTAssertTrue(app.staticTexts["You can pause here."].exists)
    app.buttons["Next sense"].tap()
    XCTAssertTrue(app.staticTexts["Notice 4 things you can feel."].exists)
    app.buttons["Save this pause"].tap()
    XCTAssertTrue(app.buttons["Pause saved"].exists)
    app.tabBars.buttons["Progress"].tap()
    XCTAssertTrue(app.staticTexts["Moments noticed"].exists)
    let screenshot = XCTAttachment(screenshot: app.screenshot())
    screenshot.lifetime = .keepAlways
    add(screenshot)
  }
  func testReflectionDraftSurvivesRelaunch() {
    let app = XCUIApplication()
    app.launch()
    app.tabBars.buttons["Home"].tap()
    openReflection(app)
    let field = app.descendants(matching: .any)["reflection.narrative"].firstMatch
    XCTAssertTrue(field.waitForExistence(timeout: 5))
    field.tap()
    field.typeText(" A simulator reflection")
    app.buttons["Close"].tap()
    app.buttons["Keep draft and close"].tap()
    app.terminate()
    app.launch()
    openReflection(app)
    XCTAssertTrue(app.descendants(matching: .any)["reflection.narrative"].firstMatch.waitForExistence(timeout: 5))
    XCTAssertTrue(
      (app.descendants(matching: .any)["reflection.narrative"].firstMatch.value as? String ?? "").contains("A simulator reflection"))
    app.swipeUp()
    app.swipeUp()
    app.buttons["Save reflection"].tap()
    XCTAssertTrue(app.buttons["Reflect on a moment"].waitForExistence(timeout: 5))
  }
}
