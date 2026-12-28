import XCTest

/// The words that the app shows in one language, and the steps that look for them.
/// JapaneseTests and ChineseTests run the same steps, each with its own words.
struct LanguageWords {
    var language: String, locale: String
    var library: String, discover: String, search: String, settings: String
    var appearance: String, looks: [String]
    var readingMode: String, modes: [String]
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

    private func keep(_ app: XCUIApplication, _ name: String) {
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
