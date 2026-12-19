import Version
extension ECMA.`427`.PURL: CustomStringConvertible {
    public var description: String {
        let path = (namespace + [name]).map(ECMA.`427`.PURL.encode).joined(separator: "/")
        let version = self.version.map { "@" + ECMA.`427`.PURL.encode($0.value) } ?? ""
        let query = qualifiers.isEmpty ? "" : "?" + qualifiers.map { $0.key + "=" + ECMA.`427`.PURL.encode($0.value) }.joined(separator: "&")
        let fragment = subpath.isEmpty ? "" : "#" + subpath.map(ECMA.`427`.PURL.encode).joined(separator: "/")
        return ECMA.`427`.scheme + ":" + type + "/" + path + version + query + fragment
    }
}
