import ECMA_427
import Testing

extension `ECMA.427.PURL Tests`.Test {
    struct Build: Sendable {
        let description: String
        let input: `ECMA.427.PURL Tests`.Test.Components
        let expected: String?
    }
}

extension `ECMA.427.PURL Tests`.Test.Build: CustomTestStringConvertible {
    var testDescription: String { description }
}
