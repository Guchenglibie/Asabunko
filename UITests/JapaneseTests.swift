import XCTest

/// The app in Japanese: the tabs, the Library, and Settings show the text of the catalog.
final class JapaneseTests: XCTestCase {
    func testShowsEachTabInJapanese() throws {
        continueAfterFailure = false
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent("asabunko-ui-\(UUID().uuidString)")
        let app = XCUIApplication()
        app.launchEnvironment["ASABUNKO_ROOT"] = folder.path
        app.launchArguments += ["-AppleLanguages", "(ja)", "-AppleLocale", "ja_JP"]
        app.launch()
        XCTAssertTrue(app.staticTexts["ライブラリ"].waitForExistence(timeout: 10), "The Library has its Japanese title.")
        XCTAssertTrue(app.staticTexts["本棚は空です"].exists, "The empty shelf is in Japanese.")
        for tab in ["発見", "検索", "設定", "ライブラリ"] {
            XCTAssertTrue(app.tab(tab).exists, "The tab \(tab) is in Japanese.")
        }
        app.tab("設定").tap()
        let look = app.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS '外観'")).firstMatch
        XCTAssertTrue(look.waitForExistence(timeout: 5), "Settings is in Japanese.")
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = "Settings in Japanese"
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    private let words = LanguageWords(
        language: "ja", locale: "ja_JP",
        library: "ライブラリ", discover: "発見", search: "検索", settings: "設定",
        appearance: "外観", looks: ["端末に合わせる", "暖かいダーク", "紙"],
        readingMode: "読書モード", modes: ["左から右", "右から左", "縦スクロール"]
    )

    func testShowsTheChoicesOfSettings() throws { try checkChoicesOfSettings(words) }
}
