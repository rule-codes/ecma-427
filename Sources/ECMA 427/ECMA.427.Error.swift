extension ECMA.`427` {
    public enum Error: Swift::Error, Equatable {
        case scheme
        case type
        case name
        case namespace
        case key(String)
        case duplicate(String)
        case subpath
        case encoding
    }
}

extension ECMA.`427`.Error: Swift.Hashable {}
