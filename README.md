# attaswift-BigInt

A fork of [attaswift/BigInt](https://github.com/attaswift/BigInt) 6.0.1: its API over rule.codes' packages. Not affiliated with attaswift.

The original is the work of attaswift, under the MIT licence, and is available at the link above. Its code in this fork keeps that licence and its notice (`LICENSE-MIT`). rule.codes' own code is under the AGPL 3.0 only, so the package as a whole is under the AGPL 3.0 (`LICENSE`), or under the [commercial licence](https://rule.codes/licence), which is not on sale yet.

The API of Károly Lőrentey's [BigInt](https://github.com/attaswift/BigInt) 6.0.1, over rule.codes' [integer](https://github.com/rule-codes/integer).

Code that is written against the original builds against this package when its manifest changes the lines below. The module is still `BigInt`, and the original's own tests pass against it.

| The original's name | What gives it here |
|---|---|
| `*` of values of two words or more, division by two words or more, `power`, `greatestCommonDivisor`, `inverse`, `squareRoot` | `Integer.Natural` of integer |
| `isPrime` | the test of integer, which is certain below 3,317,044,064,679,887,385,961,981; above it the original's choice of small divisors and random bases, tested by integer |
| Text of a value in a radix, conversion from bytes, conversion from a floating-point number | integer |
| Conversion to bytes | the fork's own code, which writes the words into the one buffer it gives back, so that it allocates as the original does |
| `BigUInt` and `BigInt`, their words and bits, addition, subtraction, shifts, bit operations and the operations on one word | the original's code, because its API and its tests read and write the words in place |
| Text to a value, random values, conversion to a floating-point number, `Codable`, `Decimal` | the original's code, because its results are its own choice: which signs it reads, which words it takes from a generator, how it rounds |

None of the arithmetic runs in constant time, as in the original: do not use it on secrets.

```swift
// The original
.package(url: "https://github.com/attaswift/BigInt", from: "6.0.1")
.product(name: "BigInt", package: "BigInt")

// This fork
.package(url: "https://github.com/rule-forks/attaswift-BigInt", branch: "main")
.product(name: "BigInt", package: "attaswift-BigInt")
```

On Apple platforms the manifest also declares at least version 27 for each platform it builds for, because this package does:

```swift
platforms: [.macOS("27.0"), .iOS("27.0")]
```

SwiftPM names a package by the last part of its URL, so the `package:` name changes in every product the manifest takes from it. A target that takes the original by the name `"BigInt"` alone also changes to `.product(…)` as above: SwiftPM accepts the short name only where the package has the product's name.

Where another dependency still takes the original, the root package also sets a mirror, with the original's URL exactly as that dependency writes it, `.git` included:

```sh
swift package config set-mirror --original https://github.com/attaswift/BigInt.git --mirror https://github.com/rule-forks/attaswift-BigInt
```

This works for a dependency that writes `.product(name: "BigInt", package: "BigInt")`. It does not work for one that writes `"BigInt"` alone, because SwiftPM then finds no package of that name; that dependency must change its manifest first. Without a mirror SwiftPM refuses two packages with the same module.

On Apple platforms a mirror helps only where the package that takes the original declares version 27 too: SwiftPM refuses a package that depends on one with a higher minimum version than its own. Most libraries declare a lower one, and such a library needs a fork of its own before it can stand beside this one there. Linux has no such limit.

Name the branch `main`: there are no version tags until rule.codes' packages have theirs. It builds with Swift 6.4 for Linux and for macOS, iOS, tvOS, watchOS and visionOS 27.

The fork's own tests, in `Fork Tests`, cover what the original's tests do not reach: the values a seeded generator gives, primes above the certain bound, the signs in a text, and products and quotients at every width.

No rule.codes package depends on this one.

## What differs from BigInt

- behaviour `BigUInt.directMultiplicationLimit`: it keeps the original's value, 1024, and has no effect. The original switches to a faster multiplication above that many words; here the multiplication of rule.codes chooses its method itself. No result changes.

## Notice

The names, the tests and the code marked above as the original's are Károly Lőrentey's, under the MIT licence in `LICENSE-MIT`. Each file that comes from the original keeps its header.

## License

- rule.codes' own code: the AGPL 3.0 only (`LICENSE`), or the [commercial licence](https://rule.codes/licence), which is not on sale yet.
- The original's code: the MIT licence (`LICENSE-MIT`).
