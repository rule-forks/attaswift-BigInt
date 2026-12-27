//
//  BigInt.swift
//  BigInt
//
//  Created by Károly Lőrentey on 2015-12-27.
//  Copyright © 2016-2017 Károly Lőrentey.
//

internal import Integer

#if canImport(Foundation)
    public import Foundation
#endif

public struct BigInt: SignedInteger, Sendable {
    public enum Sign: Sendable {
        case plus
        case minus
    }

    public typealias Magnitude = BigUInt

    public typealias Word = BigUInt.Word

    public static var isSigned: Bool {
        return true
    }

    public var magnitude: BigUInt

    public var sign: Sign

    public init(sign: Sign, magnitude: BigUInt) {
        self.sign = (magnitude.isZero ? .plus : sign)
        self.magnitude = magnitude
    }

    public var isZero: Bool {
        return magnitude.isZero
    }

    public func signum() -> BigInt {
        switch sign {
        case .plus:
            return isZero ? 0 : 1

        case .minus:
            return -1
        }
    }
}

extension BigInt {
    public static func + (a: BigInt, b: BigInt) -> BigInt {
        switch (a.sign, b.sign) {
        case (.plus, .plus):
            return BigInt(sign: .plus, magnitude: a.magnitude + b.magnitude)

        case (.minus, .minus):
            return BigInt(sign: .minus, magnitude: a.magnitude + b.magnitude)

        case (.plus, .minus):
            return a.magnitude >= b.magnitude
                ? BigInt(sign: .plus, magnitude: a.magnitude - b.magnitude)
                : BigInt(sign: .minus, magnitude: b.magnitude - a.magnitude)

        case (.minus, .plus):
            return b.magnitude >= a.magnitude
                ? BigInt(sign: .plus, magnitude: b.magnitude - a.magnitude)
                : BigInt(sign: .minus, magnitude: a.magnitude - b.magnitude)
        }
    }

    public static func += (a: inout BigInt, b: BigInt) {
        a = a + b
    }
}

extension BigInt {
    public static prefix func ~ (x: BigInt) -> BigInt {
        switch x.sign {
        case .plus:
            return BigInt(sign: .minus, magnitude: x.magnitude + 1)

        case .minus:
            return BigInt(sign: .plus, magnitude: x.magnitude - 1)
        }
    }

    public static func & (lhs: inout BigInt, rhs: BigInt) -> BigInt {
        let left = lhs.words
        let right = rhs.words
        let count = Swift.max(lhs.magnitude.count, rhs.magnitude.count)
        var words: [UInt] = []
        words.reserveCapacity(count)
        for i in 0..<count {
            words.append(left[i] & right[i])
        }
        if lhs.sign == .minus && rhs.sign == .minus {
            words.twosComplement()
            return BigInt(sign: .minus, magnitude: BigUInt(words: words))
        }
        return BigInt(sign: .plus, magnitude: BigUInt(words: words))
    }

    public static func | (lhs: inout BigInt, rhs: BigInt) -> BigInt {
        let left = lhs.words
        let right = rhs.words
        let count = Swift.max(lhs.magnitude.count, rhs.magnitude.count)
        var words: [UInt] = []
        words.reserveCapacity(count)
        for i in 0..<count {
            words.append(left[i] | right[i])
        }
        if lhs.sign == .minus || rhs.sign == .minus {
            words.twosComplement()
            return BigInt(sign: .minus, magnitude: BigUInt(words: words))
        }
        return BigInt(sign: .plus, magnitude: BigUInt(words: words))
    }

    public static func ^ (lhs: inout BigInt, rhs: BigInt) -> BigInt {
        let left = lhs.words
        let right = rhs.words
        let count = Swift.max(lhs.magnitude.count, rhs.magnitude.count)
        var words: [UInt] = []
        words.reserveCapacity(count)
        for i in 0..<count {
            words.append(left[i] ^ right[i])
        }
        if (lhs.sign == .minus) != (rhs.sign == .minus) {
            words.twosComplement()
            return BigInt(sign: .minus, magnitude: BigUInt(words: words))
        }
        return BigInt(sign: .plus, magnitude: BigUInt(words: words))
    }

    public static func &= (lhs: inout BigInt, rhs: BigInt) {
        lhs = lhs & rhs
    }

    public static func |= (lhs: inout BigInt, rhs: BigInt) {
        lhs = lhs | rhs
    }

    public static func ^= (lhs: inout BigInt, rhs: BigInt) {
        lhs = lhs ^ rhs
    }
}

extension BigInt {
    @unsafe public init(_ buffer: UnsafeRawBufferPointer) {
        unsafe self.init(signed: buffer)
    }

    @unsafe public func serializeToBuffer() -> UnsafeRawBufferPointer {
        let buffer = UnsafeMutableRawBufferPointer.allocate(byteCount: byteCount, alignment: 8)
        unsafe write(signed: buffer)
        return UnsafeRawBufferPointer(buffer)
    }

    private init(signed bytes: some BidirectionalCollection<UInt8>) {
        self.init()
        guard bytes.count > 1, let first = bytes.first else { return }
        self.sign = first & 1 == 0 ? .plus : .minus
        self.magnitude = BigUInt(Integer.Natural(bigEndian: bytes.dropFirst()))
    }

    private var byteCount: Int { magnitude.isZero ? 0 : 1 + magnitude.byteCount }

    @unsafe private func write(signed buffer: UnsafeMutableRawBufferPointer) {
        guard unsafe !buffer.isEmpty else { return }
        unsafe buffer[0] = sign == .plus ? 0 : 1
        unsafe magnitude.write(bigEndian: UnsafeMutableRawBufferPointer(rebasing: buffer[1...]))
    }

    #if canImport(Foundation)
        public init(_ data: Data) {
            self.init(signed: data)
        }

        public func serialize() -> Data {
            let buffer = unsafe serializeToBuffer()
            defer { unsafe buffer.deallocate() }
            guard let bytes = buffer.baseAddress else { return Data() }
            return unsafe Data(bytes: bytes, count: buffer.count)
        }
    #endif
}

extension BigInt {
    public func quotientAndRemainder(dividingBy y: BigInt) -> (quotient: BigInt, remainder: BigInt) {
        var a = self.magnitude
        var b = y.magnitude
        BigUInt.divide(&a, by: &b)
        return (
            BigInt(sign: self.sign == y.sign ? .plus : .minus, magnitude: a),
            BigInt(sign: self.sign, magnitude: b)
        )
    }

    public static func / (a: BigInt, b: BigInt) -> BigInt {
        return BigInt(sign: a.sign == b.sign ? .plus : .minus, magnitude: a.magnitude / b.magnitude)
    }

    public static func % (a: BigInt, b: BigInt) -> BigInt {
        return BigInt(sign: a.sign, magnitude: a.magnitude % b.magnitude)
    }

    public func modulus(_ mod: BigInt) -> BigInt {
        let remainder = self.magnitude % mod.magnitude
        return BigInt(
            self.sign == .minus && !remainder.isZero
                ? mod.magnitude - remainder
                : remainder
        )
    }
}

extension BigInt {
    public static func /= (a: inout BigInt, b: BigInt) { a = a / b }
    public static func %= (a: inout BigInt, b: BigInt) { a = a % b }
}

extension BigInt {
    public func power(_ exponent: Int) -> BigInt {
        return BigInt(
            sign: self.sign == .minus && exponent & 1 != 0 ? .minus : .plus,
            magnitude: self.magnitude.power(exponent)
        )
    }

    public func power(_ exponent: BigInt, modulus: BigInt) -> BigInt {
        precondition(!modulus.isZero)
        if modulus.magnitude == 1 { return 0 }
        if exponent.isZero { return 1 }
        if exponent == 1 { return self.modulus(modulus) }
        if exponent < 0 {
            precondition(!self.isZero)
            guard magnitude == 1 else { return 0 }
            guard sign == .minus else { return 1 }
            guard exponent.magnitude[0] & 1 != 0 else { return 1 }
            return BigInt(modulus.magnitude - 1)
        }
        let power = self.magnitude.power(
            exponent.magnitude,
            modulus: modulus.magnitude
        )
        if self.sign == .plus || exponent.magnitude[0] & 1 == 0 || power.isZero {
            return BigInt(power)
        }
        return BigInt(modulus.magnitude - power)
    }
}

extension BigInt {
    public init?<T: BinaryFloatingPoint>(exactly source: T) {
        guard let magnitude = BigUInt(exactly: source.magnitude) else { return nil }
        let sign = BigInt.Sign(source.sign)
        self.init(sign: sign, magnitude: magnitude)
    }

    public init<T: BinaryFloatingPoint>(_ source: T) {
        guard let value = BigInt(exactly: source.rounded(.towardZero)) else { preconditionFailure("BigInt cannot represent this value") }
        self = value
    }

    #if canImport(Foundation)
        public init?(exactly source: Decimal) {
            guard let magnitude = BigUInt(exactly: source.magnitude) else { return nil }
            let sign = BigInt.Sign(source.sign)
            self.init(sign: sign, magnitude: magnitude)
        }

        public init?(truncating source: Decimal) {
            guard let magnitude = BigUInt(truncating: source.magnitude) else { return nil }
            let sign = BigInt.Sign(source.sign)
            self.init(sign: sign, magnitude: magnitude)
        }
    #endif
}

extension BigInt {
    public func greatestCommonDivisor(with b: BigInt) -> BigInt {
        return BigInt(self.magnitude.greatestCommonDivisor(with: b.magnitude))
    }

    public func inverse(_ modulus: BigInt) -> BigInt? {
        guard let inv = self.magnitude.inverse(modulus.magnitude) else { return nil }
        return BigInt(self.sign == .plus || inv.isZero ? inv : modulus.magnitude - inv)
    }
}

extension BigInt {
    public static func * (a: BigInt, b: BigInt) -> BigInt {
        return BigInt(sign: a.sign == b.sign ? .plus : .minus, magnitude: a.magnitude * b.magnitude)
    }

    public static func *= (a: inout BigInt, b: BigInt) { a = a * b }
}

extension BigInt {
    public func isStrongProbablePrime(_ base: BigInt) -> Bool {
        precondition(base.sign == .plus)
        if self.sign == .minus { return false }
        return self.magnitude.isStrongProbablePrime(base.magnitude)
    }

    public func isPrime(rounds: Int = 10) -> Bool {
        if self.sign == .minus { return false }
        return self.magnitude.isPrime(rounds: rounds)
    }
}

extension BigInt {
    func shiftedLeft(by amount: Word) -> BigInt {
        return BigInt(sign: self.sign, magnitude: self.magnitude.shiftedLeft(by: amount))
    }

    mutating func shiftLeft(by amount: Word) {
        self.magnitude.shiftLeft(by: amount)
    }

    func shiftedRight(by amount: Word) -> BigInt {
        let m = self.magnitude.shiftedRight(by: amount)
        return BigInt(sign: self.sign, magnitude: self.sign == .minus && m.isZero ? 1 : m)
    }

    mutating func shiftRight(by amount: Word) {
        magnitude.shiftRight(by: amount)
        if sign == .minus, magnitude.isZero {
            magnitude.load(1)
        }
    }

    public static func &<< (left: BigInt, right: BigInt) -> BigInt {
        return left.shiftedLeft(by: right.words[0])
    }

    public static func &<<= (left: inout BigInt, right: BigInt) {
        left.shiftLeft(by: right.words[0])
    }

    public static func &>> (left: BigInt, right: BigInt) -> BigInt {
        return left.shiftedRight(by: right.words[0])
    }

    public static func &>>= (left: inout BigInt, right: BigInt) {
        left.shiftRight(by: right.words[0])
    }

    public static func << <Other: BinaryInteger>(lhs: BigInt, rhs: Other) -> BigInt {
        guard rhs >= (0 as Other) else { return lhs >> (0 - rhs) }
        return lhs.shiftedLeft(by: Word(rhs))
    }

    public static func <<= <Other: BinaryInteger>(lhs: inout BigInt, rhs: Other) {
        if rhs < (0 as Other) {
            lhs >>= (0 - rhs)
        } else {
            lhs.shiftLeft(by: Word(rhs))
        }
    }

    public static func >> <Other: BinaryInteger>(lhs: BigInt, rhs: Other) -> BigInt {
        guard rhs >= (0 as Other) else { return lhs << (0 - rhs) }
        return lhs.shiftedRight(by: Word(rhs))
    }

    public static func >>= <Other: BinaryInteger>(lhs: inout BigInt, rhs: Other) {
        if rhs < (0 as Other) {
            lhs <<= (0 - rhs)
        } else {
            lhs.shiftRight(by: Word(rhs))
        }
    }
}

extension BigInt {
    public func squareRoot() -> BigInt {
        precondition(self.sign == .plus)
        return BigInt(sign: .plus, magnitude: self.magnitude.squareRoot())
    }
}

extension BigInt {
    public mutating func negate() {
        guard !magnitude.isZero else { return }
        self.sign = self.sign == .plus ? .minus : .plus
    }

    public static func - (a: BigInt, b: BigInt) -> BigInt {
        return a + -b
    }

    public static func -= (a: inout BigInt, b: BigInt) { a = a - b }
}
