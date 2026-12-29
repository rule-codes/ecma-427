# ecma-427

An independent implementation of ECMA 427. Not affiliated with, endorsed by or certified by Ecma International.

Use this package when you need to read, build or compare Package-URLs (PURLs), the pkg: identifiers that SBOM formats use to name a package.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/ecma-427", branch: "main")`
- `.product(name: "ECMA 427", package: "ecma-427")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `ECMA 427` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### ECMA_427

- `ECMA.427` (enum)
- `ECMA.427.Error` (enum)
- `ECMA.427.PURL` (struct)
- `ECMA.427.PURL.Qualifier` (struct)
