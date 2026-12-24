//
//  String Conversion.swift
//  BigInt
//
//  Created by Károly Lőrentey on 2016-01-03.
//  Copyright © 2016-2017 Károly Lőrentey.
//

extension BigInt {
    public init?<S: StringProtocol>(_ text: S, radix: Int = 10) {
        var magnitude: BigUInt?
        var sign: Sign = .plus
        if text.first == "-" {
            sign = .minus
            let text = text.dropFirst()
            magnitude = BigUInt(text, radix: radix)
        } else if text.first == "+" {
            let text = text.dropFirst()
            magnitude = BigUInt(text, radix: radix)
        } else {
            magnitude = BigUInt(text, radix: radix)
        }
        guard let m = magnitude else { return nil }
        self.magnitude = m
        self.sign = m.isZero ? .plus : sign
    }
}

extension BigInt: ExpressibleByStringLiteral {
    private init(literal text: String) {
        guard let value = BigInt(text, radix: 10) else { preconditionFailure("Invalid BigInt literal") }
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

extension BigInt: CustomStringConvertible {
    public var description: String {
        return String(self, radix: 10)
    }
}

extension BigInt: CustomDebugStringConvertible {
    public var debugDescription: String {
        let text = String(self)
        return text + " (\(self.magnitude.bitWidth) bits)"
    }
}

extension BigInt: CustomPlaygroundDisplayConvertible {
    public var playgroundDescription: Any {
        debugDescription
    }
}
