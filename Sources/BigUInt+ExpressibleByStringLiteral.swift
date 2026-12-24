//
//  String Conversion.swift
//  BigInt
//
//  Created by Károly Lőrentey on 2016-01-03.
//  Copyright © 2016-2017 Károly Lőrentey.
//

extension BigUInt {
    fileprivate static func charsPerWord(forRadix radix: Int) -> (chars: Int, power: Word) {
        var power: Word = 1
        var overflow = false
        var count = 0
        while !overflow {
            let (high, low) = power.multipliedFullWidth(by: Word(radix))
            if high > 0 {
                overflow = true
            }

            if !overflow || (high == 1 && low == 0) {
                count += 1
                power = low
            }
        }
        return (count, power)
    }

    public init?<S: StringProtocol>(_ text: S, radix: Int = 10) {
        precondition(radix > 1 && radix < 36)
        guard !text.isEmpty else { return nil }
        let (charsPerWord, power) = BigUInt.charsPerWord(forRadix: radix)

        var words: [Word] = []
        var end = text.endIndex
        var start = end
        var count = 0
        while start != text.startIndex {
            start = text.index(before: start)
            count += 1
            if count == charsPerWord {
                guard let d = Word(text[start..<end], radix: radix) else { return nil }
                words.append(d)
                end = start
                count = 0
            }
        }
        if start != end {
            guard let d = Word(text[start..<end], radix: radix) else { return nil }
            words.append(d)
        }

        if power == 0 {
            self.init(words: words)
        } else {
            self.init()
            for d in words.reversed() {
                self.multiply(byWord: power)
                self.addWord(d)
            }
        }
    }
}

extension BigUInt: ExpressibleByStringLiteral {
    private init(literal text: String) {
        guard let value = BigUInt(text, radix: 10) else { preconditionFailure("Invalid BigUInt literal") }
        self = value
    }

    public init(unicodeScalarLiteral value: UnicodeScalar) {
        self.init(literal: String(value))
    }

    public init(extendedGraphemeClusterLiteral value: String) {
        self.init(literal: value)
    }

    public init(stringLiteral value: StringLiteralType) {
        self.init(literal: value)
    }
}

extension BigUInt: CustomStringConvertible {
    public var description: String {
        return String(self, radix: 10)
    }
}

extension BigUInt: CustomDebugStringConvertible {
    public var debugDescription: String {
        let text = String(self)
        return text + " (\(self.bitWidth) bits)"
    }
}

extension BigUInt: CustomPlaygroundDisplayConvertible {
    public var playgroundDescription: Any {
        debugDescription
    }
}
