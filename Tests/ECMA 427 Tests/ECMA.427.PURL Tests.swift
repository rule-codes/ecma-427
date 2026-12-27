import ECMA_427
import Testing
import Version

enum `ECMA.427.PURL Tests` {}

extension `ECMA.427.PURL Tests` {
    @Suite struct Test {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
    }
}

extension `ECMA.427.PURL Tests`.Test.Unit {

    @Test(arguments: `ECMA.427.PURL Tests`.Test.Parse.cases)
    func `every official parse case reads its components or fails`(example: `ECMA.427.PURL Tests`.Test.Parse) throws {
        guard let expected = example.expected else {
            #expect(throws: ECMA.`427`.Error.self) { try ECMA.`427`.PURL(example.input) }
            return
        }
        #expect(`ECMA.427.PURL Tests`.Test.Components(try ECMA.`427`.PURL(example.input)) == expected)
    }

    @Test(arguments: `ECMA.427.PURL Tests`.Test.Build.cases)
    func `every official build case builds its canonical string or fails`(example: `ECMA.427.PURL Tests`.Test.Build) throws {
        guard let expected = example.expected else {
            #expect(throws: ECMA.`427`.Error.self) { try example.input.purl() }
            return
        }
        #expect(try example.input.purl().description == expected)
    }

    @Test(arguments: `ECMA.427.PURL Tests`.Test.Roundtrip.cases)
    func `every official roundtrip case reaches its canonical string or fails`(example: `ECMA.427.PURL Tests`.Test.Roundtrip) throws {
        guard let expected = example.expected else {
            #expect(throws: ECMA.`427`.Error.self) { try ECMA.`427`.PURL(example.input) }
            return
        }
        #expect(try ECMA.`427`.PURL(example.input).description == expected)
    }

    @Test
    func `a parsed PURL exposes its components`() throws {
        let purl = try ECMA.`427`.PURL("pkg:deb/debian/curl@7.50.3-1?distro=jessie&arch=i386#usr/bin")
        #expect(purl.type == "deb")
        #expect(purl.namespace == ["debian"])
        #expect(purl.name == "curl")
        #expect(purl.version?.value == "7.50.3-1")
        #expect(purl.qualifiers.map(\.key) == ["arch", "distro"])
        #expect(purl.subpath == ["usr", "bin"])
        #expect(purl.description == "pkg:deb/debian/curl@7.50.3-1?arch=i386&distro=jessie#usr/bin")
    }

    @Test
    func `a built PURL encodes what it must and nothing else`() throws {
        let purl = try ECMA.`427`.PURL(
            type: "Generic",
            namespace: ["@scope"],
            name: "a b",
            version: Version.Opaque("1.0+build"),
            qualifiers: [try ECMA.`427`.PURL.Qualifier(key: "Download_URL", value: "https://example.com/a?b=c")]
        )
        #expect(purl.description == "pkg:generic/%40scope/a%20b@1.0%2Bbuild?download_url=https:%2F%2Fexample.com%2Fa%3Fb%3Dc")
        #expect(try ECMA.`427`.PURL(purl.description) == purl)
    }
}

extension `ECMA.427.PURL Tests`.Test.`Edge Case` {

    @Test
    func `slashes after the scheme are ignored and the scheme and type are case insensitive`() throws {
        #expect(try ECMA.`427`.PURL("PKG:///NPM/foo").description == "pkg:npm/foo")
    }

    @Test
    func `a built PURL leaves out a qualifier with an empty value`() throws {
        let purl = try ECMA.`427`.PURL(type: "npm", name: "foo", qualifiers: [try ECMA.`427`.PURL.Qualifier(key: "arch", value: "")])
        #expect(purl.qualifiers.isEmpty)
    }

    @Test
    func `a malformed escape is refused`() {
        #expect(throws: ECMA.`427`.Error.encoding) { try ECMA.`427`.PURL("pkg:npm/fo%zz") }
        #expect(throws: ECMA.`427`.Error.encoding) { try ECMA.`427`.PURL("pkg:npm/foo@1%2") }
    }

    @Test
    func `an escape that is not UTF-8 is refused`() {
        #expect(throws: ECMA.`427`.Error.encoding) { try ECMA.`427`.PURL("pkg:npm/foo%FF") }
    }

    @Test
    func `a decoded slash in a namespace segment is refused`() {
        #expect(throws: ECMA.`427`.Error.namespace) { try ECMA.`427`.PURL("pkg:npm/a%2Fb/c") }
    }

    @Test
    func `a decoded slash in a subpath segment is refused`() {
        #expect(throws: ECMA.`427`.Error.subpath) { try ECMA.`427`.PURL("pkg:npm/c#a%2Fb") }
    }

    @Test
    func `a repeated qualifier key is refused`() {
        #expect(throws: ECMA.`427`.Error.duplicate("a")) { try ECMA.`427`.PURL("pkg:npm/c?a=1&A=2") }
    }

    @Test
    func `a percent-encoded qualifier key is refused`() {
        #expect(throws: ECMA.`427`.Error.key("a%62")) { try ECMA.`427`.PURL("pkg:npm/c?a%62=1") }
    }

    @Test
    func `empty qualifier values and dot subpath segments are dropped`() throws {
        #expect(try ECMA.`427`.PURL("pkg:npm/c?b=&a=1#./x/../y/").description == "pkg:npm/c?a=1#x/y")
    }

    @Test
    func `a type must start with a letter`() {
        #expect(throws: ECMA.`427`.Error.type) { try ECMA.`427`.PURL(type: "3d", name: "c") }
    }

    @Test
    func `slashes around a name are not part of it`() throws {
        #expect(try ECMA.`427`.PURL("pkg:npm/foo//").name == "foo")
        #expect(try ECMA.`427`.PURL(type: "npm", name: "//foo/bar/").name == "foo/bar")
        #expect(throws: ECMA.`427`.Error.name) { try ECMA.`427`.PURL(type: "npm", name: "//") }
    }

    @Test(arguments: ["", "1a", "\u{E9}t\u{E9}"])
    func `a qualifier key must start with an ASCII letter`(key: String) {
        #expect(throws: ECMA.`427`.Error.key(key)) { try ECMA.`427`.PURL.Qualifier(key: key, value: "v") }
    }

    @Test(arguments: ["", "a/b"])
    func `a built PURL refuses a namespace segment that is empty or holds a slash`(segment: String) {
        #expect(throws: ECMA.`427`.Error.namespace) { try ECMA.`427`.PURL(type: "npm", namespace: ["x", segment], name: "c") }
    }

    @Test
    func `a built PURL refuses a repeated qualifier key and a slash in a subpath segment`() throws {
        let pair = [try ECMA.`427`.PURL.Qualifier(key: "a", value: "1"), try ECMA.`427`.PURL.Qualifier(key: "A", value: "2")]
        #expect(throws: ECMA.`427`.Error.duplicate("a")) { try ECMA.`427`.PURL(type: "npm", name: "c", qualifiers: pair) }
        #expect(throws: ECMA.`427`.Error.subpath) { try ECMA.`427`.PURL(type: "npm", name: "c", subpath: ["a/b"]) }
    }

    @Test
    func `an empty version is no version`() throws {
        let purl = try ECMA.`427`.PURL(type: "npm", name: "c", version: Version.Opaque(""))
        #expect(purl.version == nil)
        #expect(purl.description == "pkg:npm/c")
    }
}
