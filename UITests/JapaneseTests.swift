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
        readingMode: "読書モード", modes: ["左から右", "右から左", "縦スクロール"],
        close: "閉じる", done: "完了", continueReading: "続きを読む", readList: "読書リスト", all: "すべて", dateAdded: "追加日",
        filter: "読書リストを絞り込む", filters: ["未読", "端末にある本", "漫画", "小説"],
        pageLayout: "ページのレイアウト", fits: ["画面に合わせる", "幅に合わせる", "高さに合わせる"], taps: ["左右でめくる", "どちらの端でも次へ", "めくらない"],
        textSettings: "テキストの設定", fonts: ["明朝体", "ゴシック体"],
        pagePlace: "1 / 3 ページ", novelPlace: "第 1 話 / 全 3 話", seriesPlace: "第 1 話 /", pageCount: "1 / 3",
        addSources: "ソースを追加", sources: "ソース", sourceList: "ソースリスト", save: "保存", saved: "1 件のソースを保存しました。",
        examples: [
            "OPDS カタログ: Komga、Kavita、Calibre-web", "LNReader プラグイン (Web 小説用)",
            "Aidoku ソース", "Paperback 0.9 拡張機能", "Suwayomi サーバ (Mihon の拡張機能用)",
        ],
        kind: "Aidoku ソース", comicSource: "· 漫画",
        popularNow: "今人気の作品", popularComics: "人気の漫画", searchTitles: "作品を検索", kinds: ["すべて", "漫画", "小説"],
        notImported: "一部のファイルを読み込めませんでした。", noImages: "ファイルに画像がありません。"
    )

    func testShowsTheChoicesOfSettings() throws { try checkChoicesOfSettings(words) }
    func testShowsTheLibraryAndTheReaders() throws { try checkLibraryAndReaders(words) }
    func testShowsTheSourcesAndAnOnlineComic() throws { try checkSources(words) }
    func testShowsTheFaultOfAnImport() throws { try checkImportFault(words) }
}
