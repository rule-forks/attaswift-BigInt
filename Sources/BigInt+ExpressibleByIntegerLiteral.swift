//
//  Integer Conversion.swift
//  BigInt
//
//  Created by Károly Lőrentey on 2017-08-11.
//  Copyright © 2016-2017 Károly Lőrentey.
//

extension BigInt {
    public init() {
        self.init(sign: .plus, magnitude: 0)
    }

    public init(_ integer: BigUInt) {
        self.magnitude = integer
        self.sign = .plus
    }

    public init<T>(_ source: T) where T: BinaryInteger {
        if source >= (0 as T) {
            self.init(sign: .plus, magnitude: BigUInt(source))
        } else {
            var words = Array(source.words)
            words.twosComplement()
            self.init(sign: .minus, magnitude: BigUInt(words: words))
        }
    }

    public init?<T>(exactly source: T) where T: BinaryInteger {
        self.init(source)
    }

    public init<T>(clamping source: T) where T: BinaryInteger {
        self.init(source)
    }

    public init<T>(truncatingIfNeeded source: T) where T: BinaryInteger {
        self.init(source)
    }
}

extension BigInt: ExpressibleByIntegerLiteral {
    public init(integerLiteral value: Int64) {
        self.init(value)
    }
}
