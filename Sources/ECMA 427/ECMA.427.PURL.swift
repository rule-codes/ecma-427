extension ECMA.`427` {
    public struct PURL: Sendable, Hashable {
        public let type: String
        public let namespace: [String]
        public let name: String
        // swift-linter:disable:next raw concept
        // REASON: A package URL's version is whatever the package's ecosystem uses, such as a commit hash; looked at Version.Semantic and Version.Tools, which refuse those.
        public let version: String?
        public let qualifiers: [ECMA.`427`.PURL.Qualifier]
        public let subpath: [String]

        public init(
            type: String,
            namespace: [String] = [],
            name: String,
            // swift-linter:disable:next raw concept
            // REASON: A package URL's version is whatever the package's ecosystem uses, such as a commit hash; looked at Version.Semantic and Version.Tools, which refuse those.
            version: String? = nil,
            qualifiers: [ECMA.`427`.PURL.Qualifier] = [],
            subpath: [String] = []
        ) throws(ECMA.`427`.Error) {
            guard ECMA.`427`.PURL.isValid(type: type) else { throw .type }
            guard namespace.allSatisfy({ !$0.isEmpty && !$0.contains("/") }) else { throw .namespace }
            let name = ECMA.`427`.PURL.trimmed(name)
            guard !name.isEmpty else { throw .name }
            let qualifiers = qualifiers.filter { !$0.value.isEmpty }.sorted { $0.key < $1.key }
            if let key = ECMA.`427`.PURL.repeated(qualifiers.map(\.key)) { throw .duplicate(key) }
            let subpath = subpath.filter { !["", ".", ".."].contains($0) }
            guard subpath.allSatisfy({ !$0.contains("/") }) else { throw .subpath }
            self.type = type.lowercased()
            self.namespace = namespace
            self.name = name
            self.version = version.flatMap { $0.isEmpty ? nil : $0 }
            self.qualifiers = qualifiers
            self.subpath = subpath
        }
    }
}
