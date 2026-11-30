import XCTest

@MainActor
final class NotivaUITests: XCTestCase {
    private var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = ["--ui-testing", "-AppleLanguages", "(en)", "-AppleLocale", "en_US"]
        app.launch()
        XCTAssertTrue(app.buttons["Folders"].firstMatch.waitForExistence(timeout: 15))
    }

    private func tab(_ name: String) {
        let tab = app.tabBars.buttons[name]
        if tab.exists { tab.tap() }
        else { app.buttons[name].firstMatch.tap() }
    }
    private func field(_ identifier: String, text: String) {
        let field = app.textFields[identifier]
        XCTAssertTrue(field.waitForExistence(timeout: 5))
        field.tap()
        if let value = field.value as? String, value != field.placeholderValue, !value.isEmpty {
            field.coordinate(withNormalizedOffset: CGVector(dx: 0.98, dy: 0.5)).tap()
            field.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: value.count))
        }
        field.typeText(text)
        XCTAssertEqual(field.value as? String, text)
    }
    private func save(_ editor: String) { app.buttons[editor + ".editor.save"].tap() }
    private func assertVisible(_ text: String) {
        let element = app.staticTexts[text]
        if !element.waitForExistence(timeout: 2) || !element.isHittable {
            for _ in 0..<4 {
                app.swipeUp()
                if element.exists && element.isHittable { break }
            }
        }
        if !element.exists || !element.isHittable {
            screenshot("Missing " + text)
            let hierarchy = XCTAttachment(string: app.debugDescription)
            hierarchy.name = "Hierarchy for " + text
            hierarchy.lifetime = .keepAlways
            add(hierarchy)
        }
        XCTAssertTrue(element.exists && element.isHittable, text)
    }
    private func screenshot(_ name: String) {
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    func testOverdueTaskCanBeEditedAndSaved() {
        tab("Tasks")
        app.staticTexts["QA Overdue List"].tap()
        app.staticTexts["QA Overdue Task"].tap()
        XCTAssertTrue(app.textFields["task.editor.title"].waitForExistence(timeout: 5))
        screenshot("Overdue task editor")
        field("task.editor.title", text: "QA Overdue Task updated")
        save("task")
        assertVisible("QA Overdue Task updated")
        app.staticTexts["QA Overdue Task updated"].tap()
        XCTAssertTrue(app.textFields["task.editor.title"].waitForExistence(timeout: 5))
        app.buttons["Cancel"].tap()
        app.buttons["Add task"].tap()
        field("task.editor.title", text: "New task in overdue list")
        app.switches["Set Due Date"].tap()
        save("task")
        assertVisible("New task in overdue list")
    }

    func testOverdueListCanBeRenamedWithoutLosingTask() {
        tab("Tasks")
        app.staticTexts["QA Overdue List"].press(forDuration: 1)
        app.buttons["Edit"].tap()
        field("tasklist.editor.title", text: "QA Overdue List updated")
        save("tasklist")
        assertVisible("QA Overdue List updated")
        app.staticTexts["QA Overdue List updated"].tap()
        assertVisible("QA Overdue Task")
    }

    func testRepeatedFolderCreationAndPopulatedFolderEdit() {
        tab("Folders")
        for index in 1...3 {
            app.buttons["Add folder"].tap()
            field("folder.editor.title", text: "Created Folder \(index)")
            save("folder")
            assertVisible("Created Folder \(index)")
        }
        assertVisible("QA Folder")
        app.staticTexts["QA Folder"].press(forDuration: 1)
        app.buttons["Edit"].tap()
        field("folder.editor.title", text: "QA Folder renamed")
        save("folder")
        app.staticTexts["QA Folder renamed"].tap()
        assertVisible("QA Note")
        assertVisible("QA Overdue List")
        screenshot("Populated folder after rename")
    }

    func testCreateNoteAndTaskListInsideFolder() {
        tab("Folders")
        app.staticTexts["QA Folder"].tap()
        app.buttons["folder.detail.add"].tap()
        app.buttons["New Note"].tap()
        field("note.editor.title", text: "Nested Note")
        save("note")
        assertVisible("Nested Note")
        app.buttons["folder.detail.add"].tap()
        app.buttons["New Task List"].tap()
        field("tasklist.editor.title", text: "Nested List")
        save("tasklist")
        assertVisible("Nested List")
        app.staticTexts["Nested List"].tap()
        app.buttons["Add task"].tap()
        field("task.editor.title", text: "Nested Task")
        save("task")
        assertVisible("Nested Task")
    }

    func testQuickAddFolderSheetTransition() {
        app.buttons["Quick Add"].tap()
        app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "New Folder,")).firstMatch.tap()
        field("folder.editor.title", text: "Quick Folder")
        save("folder")
        tab("Folders")
        assertVisible("Quick Folder")
        screenshot("Quick add folder result")
    }

    func testNoteContentAutosavesAfterNavigation() {
        tab("Notes")
        app.staticTexts["QA Note"].tap()
        let content = app.textViews["note.detail.content"]
        XCTAssertTrue(content.waitForExistence(timeout: 5))
        content.tap()
        content.typeText(" Added content")
        app.buttons["note.detail.back"].tap()
        app.staticTexts["QA Note"].tap()
        XCTAssertTrue(content.waitForExistence(timeout: 5))
        XCTAssertTrue((content.value as? String ?? "").contains("Added content"))
        screenshot("Note content after reopen")
    }

    func testTabsCalendarAndSearchSmoke() {
        for name in ["Folders", "Notes", "Tasks", "Calendar", "Home"] {
            tab(name)
            XCTAssertEqual(app.state, .runningForeground)
            screenshot(name)
        }
        tab("Notes")
        let search = app.searchFields.firstMatch
        XCTAssertTrue(search.waitForExistence(timeout: 5))
        search.tap()
        search.typeText("no-matching-note-xyz")
        XCTAssertFalse(app.staticTexts["QA Note"].exists)
    }
    func testNoteMetadataCanBeEditedFromFolder() {
        tab("Folders")
        app.staticTexts["QA Folder"].tap()
        app.staticTexts["QA Note"].tap()
        app.buttons["note.detail.edit"].tap()
        field("note.editor.title", text: "QA Note renamed")
        save("note")
        assertVisible("QA Note renamed")
        app.buttons["note.detail.back"].tap()
        assertVisible("QA Note renamed")
    }

    func testSettingsAndPrivacyOpen() {
        app.buttons["Settings"].tap()
        XCTAssertTrue(app.navigationBars["Settings"].waitForExistence(timeout: 5))
        screenshot("Settings")
        app.buttons.matching(NSPredicate(format: "label CONTAINS[c] %@", "Privacy")).firstMatch.tap()
        screenshot("Privacy")
        XCTAssertEqual(app.state, .runningForeground)
    }

    func testAssignFolderThroughPickerWhenCreatingNoteAndList() {
        tab("Notes")
        app.buttons["Add note"].tap()
        field("note.editor.title", text: "Assigned Note")
        app.buttons["note.editor.folder"].tap()
        app.buttons["folder.picker.QA Folder"].tap()
        app.navigationBars.buttons["Done"].tap()
        screenshot("Note after folder selection")
        save("note")
        assertVisible("Assigned Note")
        tab("Tasks")
        app.buttons["Add task list"].tap()
        field("tasklist.editor.title", text: "Assigned List")
        let chooseFolder = app.buttons["tasklist.editor.folder"]
        if !chooseFolder.isHittable { app.swipeUp() }
        chooseFolder.tap()
        app.buttons["folder.picker.QA Folder"].tap()
        app.navigationBars.buttons["Done"].tap()
        screenshot("List after folder selection")
        save("tasklist")
        assertVisible("Assigned List")
        tab("Folders")
        app.staticTexts["QA Folder"].tap()
        screenshot("Folder with assigned content")
        assertVisible("Assigned Note")
        assertVisible("Assigned List")
    }

    func testTurkishOverdueTaskAndFolderCreation() {
        app.terminate()
        app.launchArguments = ["--ui-testing", "-AppleLanguages", "(tr)", "-AppleLocale", "tr_TR"]
        app.launch()
        XCTAssertTrue(app.buttons["Görevler"].firstMatch.waitForExistence(timeout: 10))
        tab("Görevler")
        app.staticTexts["QA Overdue List"].tap()
        app.staticTexts["QA Overdue Task"].tap()
        field("task.editor.title", text: "QA Overdue Task düzenlendi")
        save("task")
        assertVisible("QA Overdue Task düzenlendi")
        app.navigationBars.buttons.element(boundBy: 0).tap()
        tab("Klasörler")
        app.buttons["Klasör ekle"].tap()
        field("folder.editor.title", text: "Türkçe Klasör")
        save("folder")
        assertVisible("Türkçe Klasör")
        screenshot("Turkish folder creation")
    }

    func testFolderCreationCancelReopenAndKeyboardSubmitStress() {
        tab("Folders")
        for index in 1...6 {
            app.buttons["Add folder"].tap()
            XCTAssertTrue(app.buttons["folder.editor.save"].waitForExistence(timeout: 5))
            XCTAssertFalse(app.buttons["folder.editor.save"].isEnabled)
            field("folder.editor.title", text: "Discarded draft")
            app.buttons["Cancel"].tap()
            XCTAssertFalse(app.staticTexts["Discarded draft"].exists)
            app.buttons["Add folder"].tap()
            let title = "Stress Folder \(index)"
            field("folder.editor.title", text: title)
            if index.isMultiple(of: 2) {
                app.textFields["folder.editor.title"].typeText("\n")
            } else {
                save("folder")
            }
            assertVisible(title)
            XCTAssertEqual(app.state, .runningForeground)
        }
        screenshot("Folder creation stress completed")
    }

    func testMoveExistingNoteToAnotherFolderAndCancelNextMove() {
        tab("Folders")
        app.buttons["Add folder"].tap()
        field("folder.editor.title", text: "Destination")
        save("folder")
        tab("Notes")
        app.staticTexts["QA Note"].tap()
        app.buttons["note.detail.edit"].tap()
        app.buttons["note.editor.folder"].tap()
        app.buttons["folder.picker.Destination"].tap()
        app.navigationBars.buttons["Done"].tap()
        save("note")
        app.buttons["note.detail.edit"].tap()
        app.buttons["note.editor.folder"].tap()
        app.buttons["folder.picker.QA Folder"].tap()
        app.navigationBars.buttons["Done"].tap()
        app.buttons["Cancel"].tap()
        app.buttons["note.detail.back"].tap()
        tab("Folders")
        app.staticTexts["Destination"].tap()
        assertVisible("QA Note")
        screenshot("Existing note moved; second move cancelled")
    }

}
