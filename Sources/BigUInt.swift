//
//  BigUInt.swift
//  BigInt
//
//  Created by Károly Lőrentey on 2015-12-26.
//  Copyright © 2016-2017 Károly Lőrentey.
//

internal import Integer

#if canImport(Foundation)
    public import Foundation
#endif

public struct BigUInt: UnsignedInteger, Sendable {
    public typealias Word = UInt

    enum Kind {
        case inline(Word, Word)
        case slice(from: Int, to: Int)
        case array
    }

    fileprivate(set) var kind: Kind
    fileprivate(set) var storage: [Word]

    public init() {
        self.kind = .inline(0, 0)
        self.storage = []
    }

    internal init(word: Word) {
        self.kind = .inline(word, 0)
        self.storage = []
    }

    internal init(low: Word, high: Word) {
        self.kind = .inline(low, high)
        self.storage = []
    }

    public init(words: [Word]) {
        self.kind = .array
        self.storage = words
        normalize()
    }

    internal init(words: [Word], from startIndex: Int, to endIndex: Int) {
        self.kind = .slice(from: startIndex, to: endIndex)
        self.storage = words
        normalize()
    }
}

extension BigUInt {
    public static var isSigned: Bool {
        return false
    }

    public var isZero: Bool {
        switch kind {
        case .inline(0, 0): return true
        case .array: return storage.isEmpty

        default:
            return false
        }
    }

    public func signum() -> BigUInt {
        return isZero ? 0 : 1
    }
}

extension BigUInt {
    mutating func ensureArray() {
        switch kind {
        case .inline(let w0, let w1):
            kind = .array
            storage =
                w1 != 0
                ? [w0, w1]
                : w0 != 0
                    ? [w0]
                    : []

        case .slice(from: let start, to: let end):
            kind = .array
            storage = Array(storage[start..<end])

        case .array:
            break
        }
    }

    var capacity: Int {
        guard case .array = kind else { return 0 }
        return storage.capacity
    }

    mutating func reserveCapacity(_ minimumCapacity: Int) {
        switch kind {
        case .inline(let w0, let w1):
            kind = .array
            storage.reserveCapacity(minimumCapacity)
            if w1 != 0 {
                storage.append(w0)
                storage.append(w1)
            } else if w0 != 0 {
                storage.append(w0)
            }

        case .slice(from: let start, to: let end):
            kind = .array
            var words: [Word] = []
            words.reserveCapacity(Swift.max(end - start, minimumCapacity))
            words.append(contentsOf: storage[start..<end])
            storage = words

        case .array:
            storage.reserveCapacity(minimumCapacity)
        }
    }

    internal mutating func normalize() {
        switch kind {
        case .slice(from: let start, to: var end):
            assert(start >= 0 && end <= storage.count && start <= end)
            while start < end, storage[end - 1] == 0 {
                end -= 1
            }
            switch end - start {
            case 0:
                kind = .inline(0, 0)
                storage = []

            case 1:
                kind = .inline(storage[start], 0)
                storage = []

            case 2:
                kind = .inline(storage[start], storage[start + 1])
                storage = []

            case storage.count:
                assert(start == 0)
                kind = .array

            default:
                kind = .slice(from: start, to: end)
            }

        case .array where storage.last == 0:
            while storage.last == 0 {
                storage.removeLast()
            }

        default:
            break
        }
    }

    mutating func clear() {
        self.load(0)
    }

    mutating func load(_ value: BigUInt) {
        switch kind {
        case .inline, .slice:
            self = value

        case .array:
            self.storage.removeAll(keepingCapacity: true)
            self.storage.append(contentsOf: value.words)
        }
    }
}

extension BigUInt {
    var count: Int {
        switch kind {
        case .inline(let w0, let w1):
            return w1 != 0
                ? 2
                : w0 != 0
                    ? 1
                    : 0

        case .slice(from: let start, to: let end):
            return end - start

        case .array:
            return storage.count
        }
    }

    subscript(_ index: Int) -> Word {
        get {
            precondition(index >= 0)
            switch (kind, index) {
            case (.inline(let w0, _), 0): return w0
            case (.inline(_, let w1), 1): return w1

            case (.slice(from: let start, to: let end), _) where index < end - start:
                return storage[start + index]

            case (.array, _) where index < storage.count:
                return storage[index]

            default:
                return 0
            }
        }
        set(word) {
            precondition(index >= 0)
            switch (kind, index) {
            case (.inline(_, let w1), 0):
                kind = .inline(word, w1)

            case (.inline(let w0, _), 1):
                kind = .inline(w0, word)

            case (.slice(from: let start, to: let end), _) where index < end - start:
                replace(at: index, with: word)

            case (.array, _) where index < storage.count:
                replace(at: index, with: word)

            default:
                extend(at: index, with: word)
            }
        }
    }

    private mutating func replace(at index: Int, with word: Word) {
        ensureArray()
        precondition(index < storage.count)
        storage[index] = word
        if word == 0, index == storage.count - 1 {
            normalize()
        }
    }

    private mutating func extend(at index: Int, with word: Word) {
        guard word != 0 else { return }
        reserveCapacity(index + 1)
        precondition(index >= storage.count)
        storage.append(contentsOf: repeatElement(0, count: index - storage.count))
        storage.append(word)
    }

    internal func extract(_ bounds: Range<Int>) -> BigUInt {
        switch kind {
        case .inline(let w0, let w1):
            let bounds = bounds.clamped(to: 0..<2)
            if bounds == 0..<2 {
                return BigUInt(low: w0, high: w1)
            } else if bounds == 0..<1 {
                return BigUInt(word: w0)
            } else if bounds == 1..<2 {
                return BigUInt(word: w1)
            } else {
                return BigUInt()
            }

        case .slice(from: let start, to: let end):
            let s = Swift.min(end, start + Swift.max(bounds.lowerBound, 0))
            let e = Swift.max(s, (bounds.upperBound > end - start ? end : start + bounds.upperBound))
            return BigUInt(words: storage, from: s, to: e)

        case .array:
            let b = bounds.clamped(to: storage.startIndex..<storage.endIndex)
            return BigUInt(words: storage, from: b.lowerBound, to: b.upperBound)
        }
    }

    internal func extract<Bounds: RangeExpression>(_ bounds: Bounds) -> BigUInt where Bounds.Bound == Int {
        return self.extract(bounds.relative(to: 0..<Int.max))
    }
}

extension BigUInt {
    internal mutating func shiftRight(byWords amount: Int) {
        assert(amount >= 0)
        guard amount > 0 else { return }
        switch kind {
        case .inline(_, let w1) where amount == 1:
            kind = .inline(w1, 0)

        case .inline:
            kind = .inline(0, 0)

        case .slice(from: let start, to: let end):
            let s = start + amount
            if s >= end {
                kind = .inline(0, 0)
            } else {
                kind = .slice(from: s, to: end)
                normalize()
            }

        case .array:
            if amount >= storage.count {
                storage.removeAll(keepingCapacity: true)
            } else {
                storage.removeFirst(amount)
            }
        }
    }

    internal mutating func shiftLeft(byWords amount: Int) {
        assert(amount >= 0)
        guard amount > 0 else { return }
        guard !isZero else { return }
        switch kind {
        case .inline(let w0, 0) where amount == 1:
            kind = .inline(0, w0)

        case .inline(let w0, let w1):
            let c = (w1 == 0 ? 1 : 2)
            storage.reserveCapacity(amount + c)
            storage.append(contentsOf: repeatElement(0, count: amount))
            storage.append(w0)
            if w1 != 0 {
                storage.append(w1)
            }
            kind = .array

        case .slice(from: let start, to: let end):
            var words: [Word] = []
            words.reserveCapacity(amount + count)
            words.append(contentsOf: repeatElement(0, count: amount))
            words.append(contentsOf: storage[start..<end])
            storage = words
            kind = .array

        case .array:
            storage.insert(contentsOf: repeatElement(0, count: amount), at: 0)
        }
    }
}

extension BigUInt {

    internal var split: (high: BigUInt, low: BigUInt) {
        precondition(count > 1)
        let mid = middleIndex
        return (self.extract(mid...), self.extract(..<mid))
    }

    internal var middleIndex: Int {
        return (count + 1) / 2
    }

    internal var low: BigUInt {
        return self.extract(0..<middleIndex)
    }

    internal var high: BigUInt {
        return self.extract(middleIndex..<count)
    }
}

extension BigUInt {
    internal init(_ value: Integer.Natural) {
        if value.length <= 2 * Word.bitWidth, let small = value.exactly(UInt128.self) {
            self.init(low: Word(truncatingIfNeeded: small), high: Word(truncatingIfNeeded: small >> Word.bitWidth))
        } else {
            self.init(words: value.words(as: Word.self))
        }
    }
}

extension BigUInt {

    internal mutating func addWord(_ word: Word, shiftedBy shift: Int = 0) {
        precondition(shift >= 0)
        var carry = word
        var i = shift
        while carry > 0 {
            let (d, c) = self[i].addingReportingOverflow(carry)
            self[i] = d
            carry = (c ? 1 : 0)
            i += 1
        }
    }

    internal func addingWord(_ word: Word, shiftedBy shift: Int = 0) -> BigUInt {
        var r = self
        r.addWord(word, shiftedBy: shift)
        return r
    }

    internal mutating func add(_ b: BigUInt, shiftedBy shift: Int = 0) {
        precondition(shift >= 0)
        var carry = false
        var bi = 0
        let bc = b.count
        while bi < bc || carry {
            let ai = shift + bi
            let (d, c) = self[ai].addingReportingOverflow(b[bi])
            if carry {
                let (d2, c2) = d.addingReportingOverflow(1)
                self[ai] = d2
                carry = c || c2
            } else {
                self[ai] = d
                carry = c
            }
            bi += 1
        }
    }

    internal func adding(_ b: BigUInt, shiftedBy shift: Int = 0) -> BigUInt {
        var r = self
        r.add(b, shiftedBy: shift)
        return r
    }

    internal mutating func increment(shiftedBy shift: Int = 0) {
        self.addWord(1, shiftedBy: shift)
    }

    public static func + (a: BigUInt, b: BigUInt) -> BigUInt {
        return a.adding(b)
    }

    public static func += (a: inout BigUInt, b: BigUInt) {
        a.add(b, shiftedBy: 0)
    }
}

extension BigUInt {
    public static prefix func ~ (a: BigUInt) -> BigUInt {
        let count = a.count
        guard count > 2 else { return BigUInt(low: count > 0 ? ~a[0] : 0, high: count > 1 ? ~a[1] : 0) }
        return BigUInt(words: a.words.map { ~$0 })
    }

    public static func |= (a: inout BigUInt, b: BigUInt) {
        a.reserveCapacity(b.count)
        for i in 0..<b.count {
            a[i] |= b[i]
        }
    }

    public static func &= (a: inout BigUInt, b: BigUInt) {
        for i in 0..<Swift.max(a.count, b.count) {
            a[i] &= b[i]
        }
    }

    public static func ^= (a: inout BigUInt, b: BigUInt) {
        a.reserveCapacity(b.count)
        for i in 0..<b.count {
            a[i] ^= b[i]
        }
    }
}

extension BigUInt {
    public func power(_ exponent: Int) -> BigUInt {
        if exponent < 0 {
            precondition(!self.isZero)
            return self == 1 ? 1 : 0
        }
        if self <= 1 { return exponent == 0 ? 1 : self }
        return BigUInt(Integer.Natural(self).raised(to: exponent))
    }

    public func power(_ exponent: BigUInt, modulus: BigUInt) -> BigUInt {
        precondition(!modulus.isZero)
        return BigUInt(Integer.Natural(self).raised(to: Integer.Natural(exponent), modulo: Integer.Natural(modulus)))
    }
}

extension BigUInt {
    public init?<T: BinaryFloatingPoint>(exactly source: T) {
        guard let value = Integer(exactly: source), !value.isNegative else { return nil }
        self.init(value.magnitude)
    }

    public init<T: BinaryFloatingPoint>(_ source: T) {
        guard let value = BigUInt(exactly: source.rounded(.towardZero)) else { preconditionFailure("BigUInt cannot represent this value") }
        self = value
    }

    #if canImport(Foundation)
        public init?(exactly source: Decimal) {
            guard source.exponent >= 0 else { return nil }
            self.init(commonDecimal: source)
        }

        public init?(truncating source: Decimal) {
            self.init(commonDecimal: source)
        }

        private init?(commonDecimal source: Decimal) {
            var integer = source
            if source.exponent < 0 {
                var source = source
                unsafe NSDecimalRound(&integer, &source, 0, .down)
            }

            guard !integer.isZero else {
                self = 0
                return
            }
            guard integer.isFinite else { return nil }
            guard integer.sign == .plus else { return nil }
            assert(integer.floatingPointClass == .positiveNormal)

            #if os(Linux) || os(Android) || os(Windows) || os(WASI)
                guard let digits = UInt128("\(integer.significand)") else { return nil }
                let significand = BigUInt(Integer.Natural(digits))
            #else
                let significand = {
                    var start = BigUInt(0)
                    for (place, value) in integer.significand.mantissaParts.enumerated() {
                        guard value > 0 else { continue }
                        start += (1 << (place * 16)) * BigUInt(value)
                    }
                    return start
                }()
            #endif
            let exponent = BigUInt(10).power(integer.exponent)

            self = significand * exponent
        }
    #endif
}

extension BigUInt {

    public func greatestCommonDivisor(with b: BigUInt) -> BigUInt {
        return BigUInt(Integer.Natural.gcd(Integer.Natural(self), Integer.Natural(b)))
    }

    public func inverse(_ modulus: BigUInt) -> BigUInt? {
        precondition(modulus > 1)
        return Integer.Natural(self).inverted(modulo: Integer.Natural(modulus)).map { BigUInt($0) }
    }
}

extension BigUInt {

    internal func shiftedLeft(by amount: Word) -> BigUInt {
        guard amount > 0 else { return self }

        let ext = Int(amount / Word(Word.bitWidth))
        let up = Word(amount % Word(Word.bitWidth))
        let down = Word(Word.bitWidth) - up

        var result = BigUInt()
        if up > 0 {
            var i = 0
            var lowbits: Word = 0
            while i < self.count || lowbits > 0 {
                let word = self[i]
                result[i + ext] = word << up | lowbits
                lowbits = word >> down
                i += 1
            }
        } else {
            for i in 0..<self.count {
                result[i + ext] = self[i]
            }
        }
        return result
    }

    internal mutating func shiftLeft(by amount: Word) {
        guard amount > 0 else { return }

        let ext = Int(amount / Word(Word.bitWidth))
        let up = Word(amount % Word(Word.bitWidth))
        let down = Word(Word.bitWidth) - up

        if up > 0 {
            var i = 0
            var lowbits: Word = 0
            while i < self.count || lowbits > 0 {
                let word = self[i]
                self[i] = word << up | lowbits
                lowbits = word >> down
                i += 1
            }
        }
        if ext > 0 && self.count > 0 {
            self.shiftLeft(byWords: ext)
        }
    }

    internal func shiftedRight(by amount: Word) -> BigUInt {
        guard amount > 0 else { return self }
        guard amount < self.bitWidth else { return 0 }

        let ext = Int(amount / Word(Word.bitWidth))
        let down = Word(amount % Word(Word.bitWidth))
        let up = Word(Word.bitWidth) - down

        var result = BigUInt()
        if down > 0 {
            var highbits: Word = 0
            for i in (ext..<self.count).reversed() {
                let word = self[i]
                result[i - ext] = highbits | word >> down
                highbits = word << up
            }
        } else {
            for i in (ext..<self.count).reversed() {
                result[i - ext] = self[i]
            }
        }
        return result
    }

    internal mutating func shiftRight(by amount: Word) {
        guard amount > 0 else { return }
        guard amount < self.bitWidth else {
            self.clear()
            return
        }

        let ext = Int(amount / Word(Word.bitWidth))
        let down = Word(amount % Word(Word.bitWidth))
        let up = Word(Word.bitWidth) - down

        if ext > 0 {
            self.shiftRight(byWords: ext)
        }
        if down > 0 {
            var i = self.count - 1
            var highbits: Word = 0
            while i >= 0 {
                let word = self[i]
                self[i] = highbits | word >> down
                highbits = word << up
                i -= 1
            }
        }
    }

    public static func >>= <Other: BinaryInteger>(lhs: inout BigUInt, rhs: Other) {
        if rhs < (0 as Other) {
            lhs <<= (0 - rhs)
        } else if rhs >= lhs.bitWidth {
            lhs.clear()
        } else {
            lhs.shiftRight(by: UInt(rhs))
        }
    }

    public static func <<= <Other: BinaryInteger>(lhs: inout BigUInt, rhs: Other) {
        if rhs < (0 as Other) {
            lhs >>= (0 - rhs)
            return
        }
        lhs.shiftLeft(by: Word(rhs))
    }

    public static func >> <Other: BinaryInteger>(lhs: BigUInt, rhs: Other) -> BigUInt {
        if rhs < (0 as Other) {
            return lhs << (0 - rhs)
        }
        if rhs > Word.max {
            return 0
        }
        return lhs.shiftedRight(by: UInt(rhs))
    }

    public static func << <Other: BinaryInteger>(lhs: BigUInt, rhs: Other) -> BigUInt {
        if rhs < (0 as Other) {
            return lhs >> (0 - rhs)
        }
        return lhs.shiftedLeft(by: Word(rhs))
    }
}

extension BigUInt {
    public func squareRoot() -> BigUInt {
        guard let result = Integer.Natural(self).root(towardZero: 2) else { preconditionFailure() }
        return BigUInt(result.root)
    }
}

extension BigUInt {
    internal mutating func subtractWordReportingOverflow(_ word: Word, shiftedBy shift: Int = 0) -> Bool {
        precondition(shift >= 0)
        var carry: Word = word
        var i = shift
        let count = self.count
        while carry > 0 && i < count {
            let (d, c) = self[i].subtractingReportingOverflow(carry)
            self[i] = d
            carry = (c ? 1 : 0)
            i += 1
        }
        return carry > 0
    }

    internal func subtractingWordReportingOverflow(_ word: Word, shiftedBy shift: Int = 0) -> (partialValue: BigUInt, overflow: Bool) {
        var result = self
        let overflow = result.subtractWordReportingOverflow(word, shiftedBy: shift)
        return (result, overflow)
    }

    internal mutating func subtractWord(_ word: Word, shiftedBy shift: Int = 0) {
        let overflow = subtractWordReportingOverflow(word, shiftedBy: shift)
        precondition(!overflow)
    }

    internal func subtractingWord(_ word: Word, shiftedBy shift: Int = 0) -> BigUInt {
        var result = self
        result.subtractWord(word, shiftedBy: shift)
        return result
    }

    public mutating func subtractReportingOverflow(_ b: BigUInt, shiftedBy shift: Int = 0) -> Bool {
        precondition(shift >= 0)
        var carry = false
        var bi = 0
        let bc = b.count
        let count = self.count
        while bi < bc || (shift + bi < count && carry) {
            let ai = shift + bi
            let (d, c) = self[ai].subtractingReportingOverflow(b[bi])
            if carry {
                let (d2, c2) = d.subtractingReportingOverflow(1)
                self[ai] = d2
                carry = c || c2
            } else {
                self[ai] = d
                carry = c
            }
            bi += 1
        }
        return carry
    }

    public func subtractingReportingOverflow(_ other: BigUInt, shiftedBy shift: Int) -> (partialValue: BigUInt, overflow: Bool) {
        var result = self
        let overflow = result.subtractReportingOverflow(other, shiftedBy: shift)
        return (result, overflow)
    }

    public func subtractingReportingOverflow(_ other: BigUInt) -> (partialValue: BigUInt, overflow: Bool) {
        return self.subtractingReportingOverflow(other, shiftedBy: 0)
    }

    public mutating func subtract(_ other: BigUInt, shiftedBy shift: Int = 0) {
        let overflow = subtractReportingOverflow(other, shiftedBy: shift)
        precondition(!overflow)
    }

    public func subtracting(_ other: BigUInt, shiftedBy shift: Int = 0) -> BigUInt {
        var result = self
        result.subtract(other, shiftedBy: shift)
        return result
    }

    public mutating func decrement(shiftedBy shift: Int = 0) {
        self.subtract(1, shiftedBy: shift)
    }

    public static func - (a: BigUInt, b: BigUInt) -> BigUInt {
        return a.subtracting(b)
    }

    public static func -= (a: inout BigUInt, b: BigUInt) {
        a.subtract(b)
    }
}
