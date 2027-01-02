import IETF_RFC_3986

extension ECMA.`427`.PURL {
    static let allowed = IETF.RFC.`3986`.ByteSet.unreserved.union(IETF.RFC.`3986`.ByteSet(ascii: ":"))

    static func encode(_ component: String) -> String {
        String(decoding: IETF.RFC.`3986`.percentEncode(Array(component.utf8), allowing: allowed), as: UTF8.self)
    }

    static func decode(_ text: Substring) throws(ECMA.`427`.Error) -> String {
        let escapes = text.split(separator: "%", omittingEmptySubsequences: false).dropFirst()
        guard escapes.allSatisfy({ $0.prefix(2).count == 2 && $0.prefix(2).allSatisfy({ $0.isHexDigit }) }) else {
            throw .encoding
        }
        guard let decoded = String(validating: IETF.RFC.`3986`.percentDecode(Array(text.utf8)), as: UTF8.self) else {
            throw .encoding
        }
        return decoded
    }
}
