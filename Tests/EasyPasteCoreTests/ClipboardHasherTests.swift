import Foundation
import Testing
@testable import EasyPasteCore

@Test func semanticTextHashIgnoresTrailingNewlinesAndLineEndingStyle() {
    let expected = ClipboardHasher.semanticTextHash("p_ywjiluo")

    #expect(ClipboardHasher.semanticTextHash("p_ywjiluo\n") == expected)
    #expect(ClipboardHasher.semanticTextHash("p_ywjiluo\r\n\r\n") == expected)
    #expect(ClipboardHasher.semanticTextHash("p_ywjiluo\r") == expected)
    #expect(ClipboardHasher.semanticTextHash("p_ywjiluo\u{2028}") == expected)
}

@Test func semanticTextHashNormalizesUnicodeComposition() {
    #expect(
        ClipboardHasher.semanticTextHash("Cafe\u{301}")
            == ClipboardHasher.semanticTextHash("Caf\u{00E9}")
    )
}

@Test func semanticTextHashKeepsMeaningfulLeadingNewlinesAndSpacesDistinct() {
    let base = ClipboardHasher.semanticTextHash("value")

    #expect(ClipboardHasher.semanticTextHash("\nvalue") != base)
    #expect(ClipboardHasher.semanticTextHash("value ") != base)
    #expect(ClipboardHasher.semanticTextHash("value\nnext") != base)
}

@Test func semanticTextHashDoesNotMatchHistoricalTextHash() {
    let value = "same text"

    #expect(
        ClipboardHasher.semanticTextHash(value)
            != ClipboardHasher.hash("text:\(value)")
    )
}

@Test func semanticTextUpsertKeepsLatestOriginalPayload() throws {
    let directory = FileManager.default.temporaryDirectory
        .appendingPathComponent(UUID().uuidString, isDirectory: true)
    let store = ClipboardStore(fileURL: directory.appendingPathComponent("state.json"))
    let hash = ClipboardHasher.semanticTextHash("same text")
    let originalID = UUID()

    try store.upsert(ClipboardItem(
        id: originalID,
        kind: .text,
        title: "First",
        preview: "same text",
        sourceApp: "Browser",
        text: "same text",
        htmlDataBase64: Data("<span>same text</span>".utf8).base64EncodedString(),
        hash: hash
    ))
    try store.upsert(ClipboardItem(
        kind: .text,
        title: "Latest",
        preview: "same text",
        sourceApp: "Browser",
        text: "same text\n",
        htmlDataBase64: Data("<div>same text</div><br>".utf8).base64EncodedString(),
        hash: hash
    ))

    let item = try #require(store.items.first)
    #expect(store.items.count == 1)
    #expect(item.id == originalID)
    #expect(item.title == "Latest")
    #expect(item.text == "same text\n")
    #expect(
        item.htmlDataBase64
            == Data("<div>same text</div><br>".utf8).base64EncodedString()
    )
}
