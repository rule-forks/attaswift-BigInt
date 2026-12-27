#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import BigInt
    import Foundation
    import Testing

    extension Allocations {
        static let signedDividend = BigInt(1_000_003)
        static let signedDivisor = BigInt(2)
        static let signedPrime = BigInt(1_000_003)
        static let unsignedDividend = BigUInt(1_000_003)
        static let unsignedDivisor = BigUInt(2)
        static let unsignedPrime = BigUInt(1_000_003)
        static let numeral = "12345"
        static let scalar: Unicode.Scalar = "7"
        static let radix = 10
        static let integer = 12_345
        static let float = 12_345.0
        static let sign = FloatingPointSign.minus
        static let bytes: [UInt8] = [0, 1, 2, 3]
        static let data = Data(bytes)
        static let signedJSON = Data(#"["+",12345]"#.utf8)
        static let unsignedJSON = Data(#"["+",12345]"#.utf8)

        @Test
        func `BigInt is decoded`() {
            Self.record("BigInt.init(from:)", expected: 0) {
                Benchmark.consume(Result { try JSONDecoder().decode(BigInt.self, from: Self.signedJSON) })
            }
        }

        @Test
        func `BigInt is encoded`() {
            Self.record("BigInt.encode(to:)", expected: 0) {
                Benchmark.consume(Result { try JSONEncoder().encode(Self.signedDividend) })
            }
        }

        @Test
        func `BigInt is made from a string literal`() {
            Self.record("BigInt.init(stringLiteral:)", expected: 0) {
                Benchmark.consume(BigInt(stringLiteral: Self.numeral))
            }
        }

        @Test
        func `BigInt is made from a scalar literal`() {
            Self.record("BigInt.init(unicodeScalarLiteral:)", expected: 0) {
                Benchmark.consume(BigInt(unicodeScalarLiteral: Self.scalar))
            }
        }

        @Test
        func `BigInt is made from a grapheme literal`() {
            Self.record("BigInt.init(extendedGraphemeClusterLiteral:)", expected: 0) {
                Benchmark.consume(BigInt(extendedGraphemeClusterLiteral: Self.numeral))
            }
        }

        @Test
        func `BigInt is made from a buffer`() {
            Self.record("BigInt.init(_: UnsafeRawBufferPointer)", expected: 0) {
                Benchmark.consume(unsafe Self.bytes.withUnsafeBytes { unsafe BigInt($0) })
            }
        }

        @Test
        func `BigInt is made from data`() {
            Self.record("BigInt.init(_: Data)", expected: 0) {
                Benchmark.consume(BigInt(Self.data))
            }
        }

        @Test
        func `BigInt is written into a buffer`() {
            Self.record("BigInt.serializeToBuffer()", expected: 0) {
                let buffer = unsafe Self.signedDividend.serializeToBuffer()
                unsafe Benchmark.consume(buffer.count)
                unsafe buffer.deallocate()
            }
        }

        @Test
        func `BigInt is rounded to a binary float`() {
            Self.record("BinaryFloatingPoint.init(_: BigInt)", expected: 0) {
                Benchmark.consume(Double(Self.signedDividend))
            }
        }

        @Test
        func `BigInt is made exactly from an integer`() {
            Self.record("BigInt.init(exactly: T) where T: BinaryInteger", expected: 0) {
                Benchmark.consume(BigInt(exactly: Self.integer))
            }
        }

        @Test
        func `BigInt is made exactly from a float`() {
            Self.record("BigInt.init(exactly: T) where T: BinaryFloatingPoint", expected: 0) {
                Benchmark.consume(BigInt(exactly: Self.float))
            }
        }

        @Test
        func `BigInt is read from text`() {
            Self.record("BigInt.init(_:radix:)", expected: 0) {
                Benchmark.consume(BigInt(Self.numeral, radix: Self.radix))
            }
        }

        @Test
        func `BigInt is tested for probable primality`() {
            Self.record("BigInt.isStrongProbablePrime(_:)", expected: 0) {
                Benchmark.consume(Self.signedPrime.isStrongProbablePrime(Self.signedDivisor))
            }
        }

        @Test
        func `BigInt is inverted`() {
            Self.record("BigInt.inverse(_:)", expected: 0) {
                Benchmark.consume(Self.signedDivisor.inverse(Self.signedPrime))
            }
        }

        @Test
        func `BigInt is written as text`() {
            Self.record("String.init(_: BigInt, radix: Int, uppercase: Bool)", expected: 0) {
                Benchmark.consume(String(Self.signedDividend, radix: Self.radix, uppercase: false))
            }
        }

        @Test
        func `BigUInt is decoded`() {
            Self.record("BigUInt.init(from:)", expected: 0) {
                Benchmark.consume(Result { try JSONDecoder().decode(BigUInt.self, from: Self.unsignedJSON) })
            }
        }

        @Test
        func `BigUInt is encoded`() {
            Self.record("BigUInt.encode(to:)", expected: 0) {
                Benchmark.consume(Result { try JSONEncoder().encode(Self.unsignedDividend) })
            }
        }

        @Test
        func `BigUInt is made from a string literal`() {
            Self.record("BigUInt.init(stringLiteral:)", expected: 0) {
                Benchmark.consume(BigUInt(stringLiteral: Self.numeral))
            }
        }

        @Test
        func `BigUInt is made from a scalar literal`() {
            Self.record("BigUInt.init(unicodeScalarLiteral:)", expected: 0) {
                Benchmark.consume(BigUInt(unicodeScalarLiteral: Self.scalar))
            }
        }

        @Test
        func `BigUInt is made from a grapheme literal`() {
            Self.record("BigUInt.init(extendedGraphemeClusterLiteral:)", expected: 0) {
                Benchmark.consume(BigUInt(extendedGraphemeClusterLiteral: Self.numeral))
            }
        }

        @Test
        func `BigUInt is made from a buffer`() {
            Self.record("BigUInt.init(_: UnsafeRawBufferPointer)", expected: 0) {
                Benchmark.consume(unsafe Self.bytes.withUnsafeBytes { unsafe BigUInt($0) })
            }
        }

        @Test
        func `BigUInt is made from data`() {
            Self.record("BigUInt.init(_: Data)", expected: 0) {
                Benchmark.consume(BigUInt(Self.data))
            }
        }

        @Test
        func `BigUInt is written into a buffer`() {
            Self.record("BigUInt.serializeToBuffer()", expected: 0) {
                let buffer = unsafe Self.unsignedDividend.serializeToBuffer()
                unsafe Benchmark.consume(buffer.count)
                unsafe buffer.deallocate()
            }
        }

        @Test
        func `BigUInt is rounded to a binary float`() {
            Self.record("BinaryFloatingPoint.init(_: BigUInt)", expected: 0) {
                Benchmark.consume(Double(Self.unsignedDividend))
            }
        }

        @Test
        func `BigUInt is made exactly from an integer`() {
            Self.record("BigUInt.init(exactly: T) where T: BinaryInteger", expected: 0) {
                Benchmark.consume(BigUInt(exactly: Self.integer))
            }
        }

        @Test
        func `BigUInt is made exactly from a float`() {
            Self.record("BigUInt.init(exactly: T) where T: BinaryFloatingPoint", expected: 0) {
                Benchmark.consume(BigUInt(exactly: Self.float))
            }
        }

        @Test
        func `BigUInt is read from text`() {
            Self.record("BigUInt.init(_:radix:)", expected: 0) {
                Benchmark.consume(BigUInt(Self.numeral, radix: Self.radix))
            }
        }

        @Test
        func `BigUInt is tested for probable primality`() {
            Self.record("BigUInt.isStrongProbablePrime(_:)", expected: 0) {
                Benchmark.consume(Self.unsignedPrime.isStrongProbablePrime(Self.unsignedDivisor))
            }
        }

        @Test
        func `BigUInt is inverted`() {
            Self.record("BigUInt.inverse(_:)", expected: 0) {
                Benchmark.consume(Self.unsignedDivisor.inverse(Self.unsignedPrime))
            }
        }

        @Test
        func `BigUInt is written as text`() {
            Self.record("String.init(_: BigUInt, radix: Int, uppercase: Bool)", expected: 0) {
                Benchmark.consume(String(Self.unsignedDividend, radix: Self.radix, uppercase: false))
            }
        }

        @Test
        func `a sign is made from a floating point sign`() {
            Self.record("BigInt.Sign.init(_:)", expected: 0) {
                Benchmark.consume(BigInt.Sign(Self.sign))
            }
        }

        @Test
        func `a signed quotient and remainder`() {
            Self.record("BigInt.quotientAndRemainder(dividingBy:)", expected: 0) {
                Benchmark.consume(Self.signedDividend.quotientAndRemainder(dividingBy: Self.signedDivisor))
            }
        }

        @Test
        func `a signed quotient`() {
            Self.record("BigInt./(_:_:)", expected: 0) {
                Benchmark.consume(Self.signedDividend / Self.signedDivisor)
            }
        }

        @Test
        func `a signed remainder`() {
            Self.record("BigInt.%(_:_:)", expected: 0) {
                Benchmark.consume(Self.signedDividend % Self.signedDivisor)
            }
        }

        @Test
        func `a signed modulus`() {
            Self.record("BigInt.modulus(_:)", expected: 0) {
                Benchmark.consume(Self.signedDividend.modulus(Self.signedDivisor))
            }
        }

        @Test
        func `a signed value is divided in place`() {
            Self.record("BigInt./=(_:_:)", expected: 0) {
                var value = Self.signedDividend
                value /= Self.signedDivisor
                Benchmark.consume(value)
            }
        }

        @Test
        func `a signed value is reduced in place`() {
            Self.record("BigInt.%=(_:_:)", expected: 0) {
                var value = Self.signedDividend
                value %= Self.signedDivisor
                Benchmark.consume(value)
            }
        }

        @Test
        func `a signed modular power`() {
            Self.record("BigInt.power(_:modulus:)", expected: 0) {
                Benchmark.consume(Self.signedDividend.power(Self.signedDivisor, modulus: Self.signedPrime))
            }
        }

        @Test
        func `a natural is subtracted at a shift`() {
            Self.record("BigUInt.subtract(_:shiftedBy:)", expected: 0) {
                var value = Self.unsignedDividend
                value.subtract(Self.unsignedDivisor, shiftedBy: 0)
                Benchmark.consume(value)
            }
        }

        @Test
        func `a natural is decremented at a shift`() {
            Self.record("BigUInt.decrement(shiftedBy:)", expected: 0) {
                var value = Self.unsignedDividend
                value.decrement(shiftedBy: 0)
                Benchmark.consume(value)
            }
        }

        @Test
        func `a natural is subtracted in place`() {
            Self.record("BigUInt.-=(_:_:)", expected: 0) {
                var value = Self.unsignedDividend
                value -= Self.unsignedDivisor
                Benchmark.consume(value)
            }
        }
    }
#endif
