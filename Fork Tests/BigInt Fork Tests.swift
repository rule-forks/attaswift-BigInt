import BigInt
import Foundation
import Testing

@Suite struct `BigInt Fork Tests` {
    private struct Seeded: RandomNumberGenerator {
        var state: UInt64

        mutating func next() -> UInt64 {
            state &+= 0x9E37_79B9_7F4A_7C15
            return state
        }
    }

    @Test func `a seeded generator gives the values it gives with the original`() {
        var generator = Seeded(state: 12345)
        let maximum = BigUInt.randomInteger(withMaximumWidth: 130, using: &generator)
        let exact = BigUInt.randomInteger(withExactWidth: 130, using: &generator)
        let below = BigUInt.randomInteger(lessThan: BigUInt(3) << 128, using: &generator)
        #expect(String(maximum) == "80329770137867510569446203164610702414")
        #expect(String(exact) == "1051530342647014593474676225655890911373")
        #expect(String(below) == "1001883814393346285989782425851866485964")
    }

    @Test func `a value above the certain bound is tested by small divisors and random bases`() {
        let small = (BigUInt(1) << 89) - 1
        let large = (BigUInt(1) << 127) - 1
        #expect(large.isPrime())
        #expect(!(small * large).isPrime())
        #expect((small * large).isPrime(rounds: 0))
        #expect(!(large * 41).isPrime(rounds: 0))
    }

    @Test func `a strong probable prime test takes even and small candidates as they are`() {
        #expect(BigUInt(4).isStrongProbablePrime(3))
        #expect(!BigUInt(2).isStrongProbablePrime(2))
        #expect(BigUInt(1).isStrongProbablePrime(2))
        #expect(!BigUInt(3).isStrongProbablePrime(3))
    }

    @Test(arguments: [("-+5", BigInt(-5)), ("-0", 0), ("--5", nil), ("+", nil), ("", nil)])
    func `text keeps the signs the original reads`(text: String, value: BigInt?) {
        #expect(BigInt(text, radix: 10) == value)
    }

    @Test func `a value of two words and more divides back`() {
        var generator = Seeded(state: 7)
        for width in 1...600 {
            let divisor = BigUInt.randomInteger(withExactWidth: width, using: &generator)
            let quotient = BigUInt.randomInteger(withMaximumWidth: 700 - width, using: &generator)
            let remainder = BigUInt.randomInteger(lessThan: divisor, using: &generator)
            let result = (quotient * divisor + remainder).quotientAndRemainder(dividingBy: divisor)
            #expect(result.quotient == quotient)
            #expect(result.remainder == remainder)
        }
    }

    @Test func `a product is the sum of its shifted parts at every width`() {
        var generator = Seeded(state: 11)
        for width in 1...600 {
            let left = BigUInt.randomInteger(withExactWidth: width, using: &generator)
            let right = BigUInt.randomInteger(withExactWidth: 601 - width, using: &generator)
            var sum = BigUInt()
            for (index, word) in right.words.enumerated() {
                sum.multiplyAndAdd(left, word, shiftedBy: index)
            }
            #expect(left * right == sum)
        }
    }

    @Test func `signed bytes keep the sign in the first byte`() {
        #expect(Array(BigInt(-258).serialize()) == [1, 1, 2])
        #expect(Array(BigInt(258).serialize()) == [0, 1, 2])
        #expect(BigInt(0).serialize().isEmpty)
        #expect(BigInt(Data([3, 1, 2])) == -258)
        #expect(BigInt(Data([1])) == 0)
    }

    @Test func `a value between two doubles rounds as in the original`() {
        #expect(Double((BigUInt(1) << 54) + 3) == 0x1p54)
        #expect(Double((BigUInt(1) << 54) + 6) == 0x1p54 + 8)
    }
}
