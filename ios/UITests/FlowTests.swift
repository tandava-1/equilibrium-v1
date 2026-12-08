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

  /// Taps a tab until `marker` appears. Right after launch the first tab tap is
  /// sometimes dropped, the same way the reflection button's is.
  func select(_ app: XCUIApplication, tab: String, until marker: XCUIElement) {
    for _ in 0..<3 {
      app.tabBars.buttons[tab].tap()
      if marker.waitForExistence(timeout: 5) { return }
    }
    XCTFail("Tab \(tab) did not show its screen")
  }

  /// Taps until the field actually holds keyboard focus. The sheet can still be
  /// animating in when it first exists, and a tap then lands without focusing.
  func focus(_ field: XCUIElement) {
    for _ in 0..<5 {
      field.tap()
      let focused = NSPredicate(format: "hasKeyboardFocus == true")
      let wait = XCTNSPredicateExpectation(predicate: focused, object: field)
      if XCTWaiter().wait(for: [wait], timeout: 2) == .completed { return }
    }
    XCTFail("Field never took keyboard focus")
  }

  func testHomeSOSAndProgress() {
    let app = XCUIApplication()
    app.launch()
    XCTAssertTrue(app.buttons["Reflect on a moment"].waitForExistence(timeout: 10))
    select(app, tab: "SOS", until: app.staticTexts["You can pause here."])
    XCTAssertTrue(app.buttons["Next sense"].waitForExistence(timeout: 5))
    app.buttons["Next sense"].tap()
    XCTAssertTrue(app.staticTexts["Notice 4 things you can feel."].waitForExistence(timeout: 5))
    app.buttons["Save this pause"].tap()
    XCTAssertTrue(app.buttons["Pause saved"].waitForExistence(timeout: 5))
    select(app, tab: "Progress", until: app.staticTexts["Moments noticed"])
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
    focus(field)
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
