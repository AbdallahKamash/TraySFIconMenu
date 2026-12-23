//
//  SymbolSearchTests.swift
//  SF Icon Menu Tests
//

import AppKit
import Testing
@testable import SFIconMenu

// MARK: - Synonyms

@Suite struct SymbolSynonymsTests {
    @Test(arguments: [
        (0, "zero"), (9, "nine"), (13, "thirteen"), (20, "twenty"),
        (21, "twenty one"), (100, "one hundred"), (123, "one hundred twenty three"),
    ])
    func spellsNumbers(value: Int, words: String) {
        #expect(SymbolSynonyms.spell(value) == words)
    }

    @Test func numberTermsUseValueNotDigits() {
        let terms = SymbolSynonyms.terms(for: "01.circle")
        #expect(terms.contains("one"))
        #expect(!terms.contains("zero one"))
    }

    @Test func characterAndCurrencyTerms() {
        #expect(SymbolSynonyms.terms(for: "plus.circle").contains("+"))
        #expect(SymbolSynonyms.terms(for: "dollarsign").contains("$"))
        #expect(SymbolSynonyms.terms(for: "a.circle").contains("letter a"))
        // Generic "…sign" fallback.
        #expect(SymbolSynonyms.terms(for: "parkingsign").contains("parking"))
    }

    @Test func normalizesNumberWordsInQueries() {
        #expect(SymbolSynonyms.normalizeNumberWords(["twenty", "one", "circle"]) == ["21", "circle"])
        #expect(SymbolSynonyms.normalizeNumberWords(["twentyone"]) == ["21"])
        #expect(SymbolSynonyms.normalizeNumberWords(["one", "two"]) == ["1", "2"])
        #expect(SymbolSynonyms.normalizeNumberWords(["one", "hundred", "five"]) == ["105"])
        #expect(SymbolSynonyms.normalizeNumberWords(["zero"]) == ["0"])
    }
}

// MARK: - Search

@Suite struct SymbolSearchTests {
    static let names = [
        "0.circle", "1.circle", "01.circle", "9.circle", "09.circle", "19.circle", "21.circle",
        "90.circle", "circle", "circle.fill", "plus.circle", "dollarsign", "speaker.2",
    ]

    let index: SymbolSearch.Index = {
        var terms: [String: [String]] = [:]
        for name in names { terms[name] = SymbolSynonyms.terms(for: name) }
        terms["speaker.2", default: []].append("volume.2")  // a legacy name
        return SymbolSearch.makeIndex(names: names, terms: terms)
    }()

    func search(_ query: String) -> [String] {
        SymbolSearch.filter(Self.names, query: query, index: index)
    }

    @Test func tokenizesDotsHyphensAndNumberWords() {
        #expect(SymbolSearch.tokens(from: "one.circle") == ["1", "circle"])
        #expect(SymbolSearch.tokens(from: "Twenty-One Square") == ["21", "square"])
        #expect(SymbolSearch.tokens(from: "  ") == [])
    }

    @Test(arguments: ["01.circle", "1.circle", "one circle", "one.circle"])
    func findsLeadingZeroSymbolsByValue(query: String) {
        let top = Set(search(query).prefix(2))
        #expect(top == ["1.circle", "01.circle"])
    }

    @Test func wholeNumberMatchesRankBeforePartialOnes() {
        let results = search("nine")
        #expect(Set(results.prefix(2)) == ["9.circle", "09.circle"])
        // "nineteen"/"ninety" still match while typing, just lower down.
        #expect(results.firstIndex(of: "19.circle")! > 1)
    }

    @Test func findsByCharacterAndLegacyName() {
        #expect(search("+").first == "plus.circle")
        #expect(search("$").first == "dollarsign")
        #expect(search("volume").first == "speaker.2")
    }

    @Test func prefixAndShorterNamesRankFirst() {
        #expect(Array(search("circle").prefix(2)) == ["circle", "circle.fill"])
    }

    @Test func emptyQueryReturnsEverythingAndNonsenseReturnsNothing() {
        #expect(search("") == Self.names)
        #expect(search("zzzz").isEmpty)
    }
}

// MARK: - Release labels

@Suite struct SymbolReleaseTests {
    @Test(arguments: [
        ("2019", "1"), ("2024.3", "6.3"), ("2025", "7"), ("2025.1", "7.1"),
        // Apple jumped from SF Symbols 7 to 27, matching its OS versions.
        ("2026", "27"), ("2026.1", "27.1"), ("2026.2", "27.2"), ("2026.3", "27.3"),
    ])
    func followsApplesVersionNumbers(release: String, version: String) {
        #expect(SymbolRelease(release).sfSymbolsVersion == version)
    }
}

// MARK: - Bundled data (loads the real metadata from the host app)

@Suite struct SymbolDataTests {
    @Test func loadsCatalogFromBundle() {
        let data = loadSymbolData()
        #expect(data.allSymbols.count > 5000)
        #expect(data.categories.first?.key == "all")
        // Localized variants are hidden from the grid…
        #expect(!data.allSymbols.contains("0.circle.ar"))
        // …but reachable through the variants menu.
        #expect(data.variants["0.circle"]?.contains("0.circle.ar") == true)
        #expect(data.availabilityDescription(for: "star.fill")?.contains("SF Symbols 1") == true)
    }

    @Test func realSearchFindsZeroCircle() {
        let data = loadSymbolData()
        let results = SymbolSearch.filter(data.allSymbols, query: "zero", index: data.searchIndex)
        #expect(results.first == "0.circle")
    }
}

// MARK: - Shortcut

@Suite @MainActor struct HotKeyCombinationTests {
    func event(_ keyCode: UInt16, _ chars: String, _ flags: NSEvent.ModifierFlags) -> NSEvent {
        NSEvent.keyEvent(
            with: .keyDown, location: .zero, modifierFlags: flags, timestamp: 0, windowNumber: 0,
            context: nil, characters: chars, charactersIgnoringModifiers: chars, isARepeat: false,
            keyCode: keyCode)!
    }

    @Test func defaultIsShiftCommandT() {
        #expect(HotKeyCombination.default.displayString == "⇧⌘T")
    }

    @Test func acceptsRealShortcuts() {
        #expect(HotKeyCombination(event: event(49, " ", .option))?.displayString == "⌥Space")
        #expect(HotKeyCombination(event: event(1, "s", .control))?.displayString == "⌃S")
        #expect(HotKeyCombination(event: event(97, "", []))?.displayString == "F6")
    }

    @Test func rejectsKeysThatWouldBlockTyping() {
        #expect(HotKeyCombination(event: event(17, "t", [])) == nil)
        #expect(HotKeyCombination(event: event(17, "t", .shift)) == nil)
    }
}

// MARK: - Inline insert

@Suite struct InsertTextTests {
    @Test(arguments: [
        ("Image(systemName: \"", "star.fill"),                    // inside quotes → just the name
        ("Image(systemName:", " \"star.fill\""),                 // right after the label → quoted
        ("Image(systemName: ", "\"star.fill\""),
        ("Label(\"Fav\", systemImage: ", "\"star.fill\""),
        ("NSImage(systemSymbolName: ", "\"star.fill\""),
        ("let name = ", "star.fill"),                            // anywhere else → plain name
        ("", "star.fill"),
    ])
    func automaticInsertion(before: String, expected: String) {
        #expect(InsertText.text(for: "star.fill", before: before, style: .automatic) == expected)
    }

    @Test func closedQuotesAreNotTreatedAsInsideQuotes() {
        // `"a" ` has an even number of quotes: the cursor is outside them.
        #expect(InsertText.text(for: "star", before: "Text(\"a\") ", style: .automatic) == "star")
    }

    @Test func quotesOnEarlierLinesDoNotCount() {
        // The text before the cursor can start halfway through a string on an earlier line.
        let before = "lo, world\")\n    Image(systemName: \""
        #expect(InsertText.text(for: "star", before: before, style: .imageCall) == "star")
        // …and a closed string on the cursor's own line still isn't "inside quotes".
        #expect(InsertText.text(for: "star", before: "\"a\nText(\"b\") ", style: .imageCall) == "Image(systemName: \"star\")")
    }

    @Test func optionReturnInsertsImageCall() {
        #expect(InsertText.text(for: "star", before: "VStack { ", style: .imageCall) == "Image(systemName: \"star\")")
        // Already inside quotes: don't nest a second Image(...).
        #expect(InsertText.text(for: "star", before: "Image(systemName: \"", style: .imageCall) == "star")
    }
}

@Suite @MainActor struct EditorFileNameTests {
    @Test func readsXcodeDocumentURL() {
        #expect(EditorContext.swiftFileName(document: "file:///Users/me/App/ContentView.swift", title: "App") == "ContentView.swift")
    }

    @Test func readsVSCodeTitle() {
        #expect(EditorContext.swiftFileName(document: nil, title: "● AppDelegate.swift — SF Icon Menu") == "AppDelegate.swift")
        #expect(EditorContext.swiftFileName(document: nil, title: "Package.swift - App - Visual Studio Code") == "Package.swift")
    }

    @Test func ignoresNonSwiftFiles() {
        #expect(EditorContext.swiftFileName(document: "file:///Users/me/README.md", title: "README.md — App") == nil)
        #expect(EditorContext.swiftFileName(document: nil, title: "notes.swiftpm — x") == nil)
    }
}

@Suite @MainActor struct KeyCodeTests {
    @Test func findsThePasteKeyInTheCurrentLayout() throws {
        // Whatever layout the tests run under, some key must mean ⌘V.
        let key = try #require(KeyCode.forCommandShortcut("v"))
        #expect(key < 128)
    }
}

// MARK: - Inline insert preferences

@Suite @MainActor struct InlineInsertPreferenceTests {
    @Test func nameOnlyNeverAddsQuotes() {
        #expect(InsertText.text(for: "star", before: "Image(systemName: ", style: .nameOnly) == "star")
        #expect(InsertText.text(for: "star", before: "Image(systemName: \"", style: .nameOnly) == "star")
    }

    @Test func optionReturnAlwaysOffersTheAlternative() {
        typealias Format = InlineInsertPreferences.Format
        #expect(Format.smart.returnStyle == .automatic)
        #expect(Format.smart.optionReturnStyle == .imageCall)
        #expect(Format.nameOnly.optionReturnStyle == .imageCall)
        // When Return already inserts Image(systemName:), ⌥Return falls back to smart.
        #expect(Format.imageCall.returnStyle == .imageCall)
        #expect(Format.imageCall.optionReturnStyle == .automatic)
    }

    @Test func editorGroupsCoverEveryKnownEditor() {
        let all = InlineInsertPreferences.Editor.allCases.reduce(into: Set<String>()) { $0.formUnion($1.bundleIDs) }
        #expect(all == EditorContext.editorBundleIDs)
        #expect(all.contains("com.apple.dt.Xcode"))
        #expect(all.contains("com.microsoft.VSCode"))
    }

    @Test func defaultsAreRegistered() {
        InlineInsertPreferences.registerDefaults()
        #expect(InlineInsertPreferences.suggestionRange.contains(InlineInsertPreferences.maxSuggestions))
        #expect(InlineInsertPreferences.Scope.allCases.count == 2)
    }
}
