import UIKit
import XCTest

/// The words that the app shows in one language, and the steps that look for them.
/// JapaneseTests and ChineseTests run the same steps, each with its own words.
struct LanguageWords {
    var language: String, locale: String
    var library: String, discover: String, search: String, settings: String
    var appearance: String, looks: [String]
    var readingMode: String, modes: [String]
    var close: String, done: String, continueReading: String, readList: String, all: String, dateAdded: String
    var filter: String, filters: [String]
    var pageLayout: String, fits: [String], taps: [String]
    var textSettings: String, fonts: [String]
    var pagePlace: String, novelPlace: String, seriesPlace: String, pageCount: String
    var addSources: String, sources: String, sourceList: String, save: String, saved: String
    var examples: [String], kind: String, comicSource: String
    var popularNow: String, popularComics: String, searchTitles: String, kinds: [String]
    var notImported: String, noImages: String
}

extension XCTestCase {
    private func launch(_ words: LanguageWords) throws -> (app: XCUIApplication, folder: URL) {
        continueAfterFailure = false
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent("asabunko-ui-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let app = XCUIApplication()
        app.launchEnvironment["ASABUNKO_ROOT"] = folder.appendingPathComponent("library").path
        app.launchArguments += ["-AppleLanguages", "(\(words.language))", "-AppleLocale", words.locale]
        // These settings stay on the device, so another test can leave them changed.
        app.launchArguments += ["-appearance", "system", "-library.order", "added", "-reading.private", "NO"]
        app.launch()
        XCTAssertTrue(app.tab(words.library).waitForExistence(timeout: 10))
        return (app, folder)
    }

    /// Settings shows the look and the reading mode, and each choice of the two menus.
    func checkChoicesOfSettings(_ words: LanguageWords) throws {
        let (app, _) = try launch(words)
        app.tab(words.settings).tap()
        for (name, choices) in [(words.appearance, words.looks), (words.readingMode, words.modes)] {
            let picker = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", name)).firstMatch
            app.reveal(picker)
            picker.tap()
            for choice in choices { XCTAssertTrue(app.buttons[choice].firstMatch.waitForExistence(timeout: 5), "The choice \(choice) shows.") }
            keep(app, "\(words.language) \(name)")
            // The first look is the look of the device, and the default mode is from the right to the left.
            app.buttons[name == words.appearance ? choices[0] : choices[1]].firstMatch.tap()
        }
    }

    /// A comic and a novel from files: the reader, its menus, and the Library.
    func checkLibraryAndReaders(_ words: LanguageWords) throws {
        let (app, folder) = try launch(words)
        let comic = folder.appendingPathComponent("Harbor_Light.cbz"), novel = folder.appendingPathComponent("Quiet_Mornings.epub")
        try StoredZip.write((1...3).map { ("\($0).jpg", Self.colour($0)) }, to: comic)
        try StoredZip.write(NovelBook.epub, to: novel)

        app.open(comic)
        let first = app.button(containing: "Harbor Light")
        XCTAssertTrue(first.waitForExistence(timeout: 30))
        first.tap()
        XCTAssertTrue(app.staticTexts[words.pageCount].waitForExistence(timeout: 10), "The reader counts the pages.")
        app.buttons[words.readingMode].tap()
        for mode in words.modes { XCTAssertTrue(app.buttons[mode].firstMatch.waitForExistence(timeout: 5), "The mode \(mode) shows.") }
        keep(app, "\(words.language) modes of the reader")
        app.buttons[words.modes[0]].firstMatch.tap()
        app.buttons[words.pageLayout].tap()
        for choice in words.fits + words.taps { XCTAssertTrue(app.buttons[choice].firstMatch.waitForExistence(timeout: 5), "The choice \(choice) shows.") }
        keep(app, "\(words.language) page layout")
        app.buttons[words.fits[0]].firstMatch.tap()
        app.buttons[words.close].tap()

        app.open(novel)
        let second = app.button(containing: "Quiet Mornings")
        XCTAssertTrue(second.waitForExistence(timeout: 30))
        second.tap()
        XCTAssertTrue(app.staticTexts[words.novelPlace].waitForExistence(timeout: 10), "The reader counts the chapters of the novel.")
        // The app keeps the place of a novel when the text moves, and the text can come after the bars.
        XCTAssertTrue(app.webViews.staticTexts.matching(NSPredicate(format: "label CONTAINS 'A quiet line'")).firstMatch.waitForExistence(timeout: 60), "The text shows.")
        app.webViews.firstMatch.swipeUp(velocity: .slow)
        if !app.buttons[words.textSettings].exists { app.webViews.firstMatch.tap() }
        app.buttons[words.textSettings].tap()
        for font in words.fonts { XCTAssertTrue(app.buttons[font].waitForExistence(timeout: 5), "The font \(font) shows.") }
        keep(app, "\(words.language) fonts")
        app.swipeDown(velocity: .fast)
        if !app.buttons[words.close].isHittable { app.swipeDown(velocity: .fast) }
        app.buttons[words.close].tap()

        XCTAssertTrue(app.staticTexts[words.continueReading].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts[words.pagePlace].exists, "The comic has its page.")
        XCTAssertTrue(app.staticTexts[words.novelPlace].waitForExistence(timeout: 5), "The novel has its chapter.")
        XCTAssertTrue(app.staticTexts[words.readList].exists)
        XCTAssertTrue(app.buttons[words.all].exists)
        XCTAssertEqual(app.buttons.matching(NSPredicate(format: "value == %@", words.dateAdded)).count, 1, "The order of the read list shows.")
        keep(app, "\(words.language) library")
        app.buttons[words.filter].tap()
        for filter in words.filters { XCTAssertTrue(app.buttons[filter].firstMatch.waitForExistence(timeout: 5), "The filter \(filter) shows.") }
        keep(app, "\(words.language) filters")
    }

    /// The Sources pages, Discover, Search, and the place in an online comic, with the test server.
    func checkSources(_ words: LanguageWords) throws {
        guard let server = ProcessInfo.processInfo.environment["SERVER_URL"], !server.isEmpty else { throw XCTSkip("SERVER_URL is not set.") }
        let (app, _) = try launch(words)
        app.tab(words.settings).tap()
        app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", words.sources)).firstMatch.tap()
        app.buttons[words.addSources].tap()
        for example in words.examples { XCTAssertTrue(app.staticTexts[example].waitForExistence(timeout: 5), "The example \(example) shows.") }
        let box = app.textViews[words.sourceList]
        box.tap()
        box.typeText(server + "/aidoku/index.min.json")
        app.saveSourceList(done: words.done, save: words.save)
        XCTAssertTrue(app.staticTexts[words.saved].waitForExistence(timeout: 5))
        keep(app, "\(words.language) source list")
        app.goBack()
        XCTAssertTrue(app.staticTexts[words.kind].waitForExistence(timeout: 10), "The header is the kind of the list.")
        let source = app.button(containing: words.comicSource)
        XCTAssertTrue(source.waitForExistence(timeout: 20), "The installed source says that it has comics.")
        keep(app, "\(words.language) sources")

        app.tab(words.discover).tap()
        XCTAssertTrue(app.staticTexts[words.popularNow].waitForExistence(timeout: 20))
        app.reveal(app.staticTexts[words.popularComics])
        keep(app, "\(words.language) discover")

        app.tab(words.search).tap()
        let field = app.textFields[words.searchTitles]
        XCTAssertTrue(field.waitForExistence(timeout: 5))
        field.tap()
        field.typeText("sunrise\n")
        let series = app.button(containing: "Aidoku Sunrise")
        XCTAssertTrue(series.waitForExistence(timeout: 10))
        for kind in words.kinds { XCTAssertTrue(app.buttons[kind].exists, "The kind \(kind) shows.") }
        keep(app, "\(words.language) search")
        series.tap()
        let chapter = app.button(containing: "Ch. 1: Opening")
        XCTAssertTrue(chapter.waitForExistence(timeout: 10))
        chapter.tap()
        XCTAssertTrue(app.buttons[words.close].waitForExistence(timeout: 15))
        sleep(2)
        app.buttons[words.close].tap()
        app.tab(words.library).tap()
        XCTAssertTrue(app.staticTexts.matching(NSPredicate(format: "label BEGINSWITH %@", words.seriesPlace)).firstMatch.waitForExistence(timeout: 5),
                      "An online comic has its own word for a chapter.")
        keep(app, "\(words.language) library with an online comic")
    }

    /// A file that Asabunko cannot import gives a message in the language of the app.
    func checkImportFault(_ words: LanguageWords) throws {
        let (app, folder) = try launch(words)
        let file = folder.appendingPathComponent("Empty.cbz")
        try StoredZip.write([("note.txt", Data("No image is here.".utf8))], to: file)
        app.open(file)
        let message = app.alerts.staticTexts.matching(NSPredicate(format: "label CONTAINS %@ AND label CONTAINS %@", words.notImported, words.noImages)).firstMatch
        XCTAssertTrue(message.waitForExistence(timeout: 15))
        keep(app, "\(words.language) import fault")
    }

    private func keep(_ app: XCUIApplication, _ name: String) {
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    private static func colour(_ number: Int) -> Data {
        let size = CGSize(width: 600, height: 900)
        return UIGraphicsImageRenderer(size: size).image { context in
            UIColor(hue: CGFloat(number) / 6, saturation: 0.35, brightness: 0.9, alpha: 1).setFill()
            context.fill(CGRect(origin: .zero, size: size))
        }.jpegData(compressionQuality: 0.7)!
    }
}
