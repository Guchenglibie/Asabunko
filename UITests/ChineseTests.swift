import XCTest

/// The app in Simplified Chinese: the tabs, the Library, and Settings show the text of the catalog.
final class ChineseTests: XCTestCase {
    func testShowsEachTabInSimplifiedChinese() throws {
        continueAfterFailure = false
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent("asabunko-ui-\(UUID().uuidString)")
        let app = XCUIApplication()
        app.launchEnvironment["ASABUNKO_ROOT"] = folder.path
        // A device in Chinese asks for zh-Hans-CN, so the test also checks that this finds the zh-Hans text.
        app.launchArguments += ["-AppleLanguages", "(zh-Hans-CN)", "-AppleLocale", "zh_CN"]
        app.launch()
        XCTAssertTrue(app.staticTexts["书架是空的"].waitForExistence(timeout: 10), "The empty shelf is in Chinese.")
        // An iPad and a wide phone show the tabs outside a tab bar, so the test looks for the buttons.
        for tab in ["书库", "发现", "搜索", "设置"] {
            XCTAssertTrue(app.buttons[tab].firstMatch.exists, "The tab \(tab) is in Chinese.")
        }
        app.buttons["设置"].firstMatch.tap()
        let look = app.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS '外观'")).firstMatch
        XCTAssertTrue(look.waitForExistence(timeout: 5), "Settings is in Chinese.")
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = "Settings in Chinese"
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
