//
//  Floating Point Conversion.swift
//  BigInt
//
//  Created by Károly Lőrentey on 2017-08-11.
//  Copyright © 2016-2017 Károly Lőrentey.
//

#if canImport(Foundation)
    public import Foundation
#endif

#if canImport(Foundation)
    extension Decimal {
        public init(_ value: BigUInt) {
            guard let greatest = BigUInt(exactly: Decimal.greatestFiniteMagnitude), value < greatest else {
                self = .greatestFiniteMagnitude
                return
            }
            guard !value.isZero else {
                self = 0
                return
            }

            guard let value = Decimal(string: "\(value)") else { preconditionFailure("A decimal numeral is a Decimal") }
            self = value
        }

        public init(_ value: BigInt) {
            if value >= 0 {
                self.init(BigUInt(value))
            } else {
                self.init(value.magnitude)
                self *= -1
            }
        }
    }
#endif

#if canImport(Foundation) && !(os(Linux) || os(Android) || os(Windows) || os(WASI))
    extension Decimal {
        fileprivate var mantissaParts: [UInt16] {
            [
                _mantissa.0,
                _mantissa.1,
                _mantissa.2,
                _mantissa.3,
                _mantissa.4,
                _mantissa.5,
                _mantissa.6,
                _mantissa.7,
            ]
        }
    }
#endif
