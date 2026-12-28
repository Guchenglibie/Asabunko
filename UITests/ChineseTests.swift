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
        for tab in ["书库", "发现", "搜索", "设置"] {
            XCTAssertTrue(app.tab(tab).exists, "The tab \(tab) is in Chinese.")
        }
        app.tab("设置").tap()
        let look = app.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS '外观'")).firstMatch
        XCTAssertTrue(look.waitForExistence(timeout: 5), "Settings is in Chinese.")
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = "Settings in Chinese"
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    private let words = LanguageWords(
        language: "zh-Hans-CN", locale: "zh_CN",
        library: "书库", discover: "发现", search: "搜索", settings: "设置",
        appearance: "外观", looks: ["跟随系统", "暖色深色", "纸张"],
        readingMode: "阅读模式", modes: ["从左到右", "从右到左", "垂直滚动"]
    )

    func testShowsTheChoicesOfSettings() throws { try checkChoicesOfSettings(words) }
}
