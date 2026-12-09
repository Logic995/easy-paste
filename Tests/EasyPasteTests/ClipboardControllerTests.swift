import AppKit
import EasyPasteCore
import Testing
@testable import EasyPaste

@Test @MainActor func copyingFileURLWritesExactlyOneFile() throws {
    let pasteboard = NSPasteboard.withUniqueName()
    defer { pasteboard.releaseGlobally() }
    let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    let store = ClipboardStore(fileURL: directory.appendingPathComponent("state.json"))
    let controller = ClipboardController(store: store, pasteboard: pasteboard, onChange: {})
    let text = "file:///tmp/easypaste%20file.md"
    let item = ClipboardItem(kind: .url, title: "File", preview: text,
                             sourceApp: "Finder", text: text, hash: "file")

    try controller.copy(item, transform: .original)

    #expect(pasteboard.pasteboardItems?.count == 1)
    let urls = pasteboard.readObjects(forClasses: [NSURL.self],
                                     options: [.urlReadingFileURLsOnly: true]) as? [URL]
    #expect(urls == [URL(string: text)!])
    #expect(pasteboard.string(forType: .string) == text)
    #expect(pasteboard.string(forType: .URL) == text)
}

@Test @MainActor func copyingWebURLPreservesLinkAndPlainTextInOneItem() throws {
    let pasteboard = NSPasteboard.withUniqueName()
    defer { pasteboard.releaseGlobally() }
    let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    let store = ClipboardStore(fileURL: directory.appendingPathComponent("state.json"))
    let controller = ClipboardController(store: store, pasteboard: pasteboard, onChange: {})
    let text = "https://example.com/page?q=value"
    let item = ClipboardItem(kind: .url, title: "Link", preview: text,
                             sourceApp: "Browser", text: text, hash: "link")

    try controller.copy(item, transform: .original)

    #expect(pasteboard.pasteboardItems?.count == 1)
    #expect(pasteboard.string(forType: .string) == text)
    #expect(pasteboard.string(forType: .URL) == text)
    #expect(pasteboard.string(forType: .fileURL) == nil)
}
