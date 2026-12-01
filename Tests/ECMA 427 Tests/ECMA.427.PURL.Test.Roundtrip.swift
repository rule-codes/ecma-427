import ECMA_427
import Testing

extension `ECMA.427.PURL Tests`.Test {
    struct Roundtrip: Sendable {
        let description: String
        let input: String
        let expected: String?
    }
}

extension `ECMA.427.PURL Tests`.Test.Roundtrip: CustomTestStringConvertible {
    var testDescription: String { description }
}
