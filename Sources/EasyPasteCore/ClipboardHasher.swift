import CryptoKit
import Foundation

public enum ClipboardHasher {
    /// Semantic identity for newly captured text. The version marker keeps this
    /// independent from historical hashes, so existing records are not merged
    /// or migrated when the normalization policy changes.
    public static func semanticTextHash(_ value: String) -> String {
        var normalized = value
            .replacingOccurrences(of: "\r\n", with: "\n")
            .replacingOccurrences(of: "\r", with: "\n")
            .precomposedStringWithCanonicalMapping

        var end = normalized.endIndex
        while end > normalized.startIndex {
            let previous = normalized.index(before: end)
            let character = normalized[previous]
            guard character.unicodeScalars.allSatisfy(CharacterSet.newlines.contains) else {
                break
            }
            end = previous
        }
        if end < normalized.endIndex {
            normalized.removeSubrange(end...)
        }

        return hash("text:v2:\(normalized)")
    }

    public static func hash(_ value: String) -> String {
        hash(Data(value.utf8))
    }

    public static func hash(_ data: Data) -> String {
        SHA256.hash(data: data)
            .map { String(format: "%02x", $0) }
            .joined()
    }
}
