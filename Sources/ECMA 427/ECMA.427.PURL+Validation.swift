extension ECMA.`427`.PURL {
    static func isValid(type: String) -> Bool {
        guard let first = type.first, first.isASCII, first.isLetter else { return false }
        return type.allSatisfy { $0.isASCII && ($0.isLetter || $0.isNumber || $0 == "." || $0 == "-") }
    }

    static func trimmed(_ name: String) -> String {
        guard let first = name.firstIndex(where: { $0 != "/" }) else { return "" }
        guard let last = name.lastIndex(where: { $0 != "/" }) else { return "" }
        if first == name.startIndex && name.index(after: last) == name.endIndex { return name }
        return String(name[first...last])
    }

    static func isEmpty(segment: String) -> Bool {
        segment.isEmpty || segment == "." || segment == ".."
    }

    static func normalized(_ qualifiers: [ECMA.`427`.PURL.Qualifier]) -> [ECMA.`427`.PURL.Qualifier] {
        let present =
            qualifiers.allSatisfy { !$0.value.isEmpty }
            ? qualifiers : qualifiers.filter { !$0.value.isEmpty }
        let ordered = zip(present, present.dropFirst()).allSatisfy { $0.0.key <= $0.1.key }
        return ordered ? present : present.sorted { $0.key < $1.key }
    }

    static func repeated(_ qualifiers: [ECMA.`427`.PURL.Qualifier]) -> String? {
        zip(qualifiers, qualifiers.dropFirst()).first { $0.0.key == $0.1.key }?.0.key
    }
}
