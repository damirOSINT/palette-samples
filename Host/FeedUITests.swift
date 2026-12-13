import XCTest

final class FeedUITests: XCTestCase {
  @MainActor
  func testFeed() throws {
    continueAfterFailure = false
    let app = XCUIApplication()
    app.launchArguments = ["--preview-Feed", "--custom", "-AppleLanguages", "(ru)", "-AppleLocale", "ru_RU"]
    app.launch()
    let like = app.buttons["like.Maskx_Shorts"]
    XCTAssertTrue(like.waitForExistence(timeout: 15))
    let point = app.coordinate(withNormalizedOffset: CGVector(dx: 0.42, dy: 0.45))
    point.doubleTap()
    XCTAssertEqual(like.value as? String, "498")
    point.doubleTap()
    XCTAssertEqual(like.value as? String, "498")
    app.swipeUp()
    let next = app.buttons["like.dingus21"]
    XCTAssertTrue(next.waitForExistence(timeout: 5))
    XCTAssertTrue(next.isHittable)
    XCTAssertEqual(next.value as? String, "497")
    point.tap()
    XCTAssertTrue(app.buttons["Закрыть ленту"].waitForExistence(timeout: 5))
    app.swipeDown()
    XCTAssertTrue(like.waitForExistence(timeout: 5))
    XCTAssertTrue(like.isHittable)
    XCTAssertEqual(like.value as? String, "498")
    let comments = app.buttons["comments.Maskx_Shorts"]
    comments.tap()
    let send = app.buttons["comments.send"]
    XCTAssertTrue(send.waitForExistence(timeout: 5))
    XCTAssertFalse(send.isEnabled)
    let field = app.descendants(matching: .any).matching(identifier: "comments.draft").firstMatch
    field.tap()
    field.typeText("Gubby")
    XCTAssertTrue(send.isEnabled)
    send.tap()
    XCTAssertTrue(app.staticTexts["Gubby"].waitForExistence(timeout: 5))
    XCTAssertFalse(send.isEnabled)
    app.buttons["comments.close"].tap()
    XCTAssertEqual(comments.value as? String, "1")
    like.tap()
    XCTAssertEqual(like.value as? String, "497")
  }
}
