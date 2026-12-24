//
//  Codable.swift
//  BigInt
//
//  Created by Károly Lőrentey on 2017-8-11.
//  Copyright © 2016-2017 Károly Lőrentey.
//

extension BigInt: Codable {
    public init(from decoder: any Decoder) throws {
        if let container = try? decoder.singleValueContainer(), let stringValue = try? container.decode(String.self) {
            if stringValue.hasPrefix("0x") || stringValue.hasPrefix("0X") {
                guard let bigUInt = BigUInt(stringValue.dropFirst(2), radix: 16) else {
                    throw DecodingError.dataCorruptedError(in: container, debugDescription: "Invalid hexadecimal BigInt string")
                }
                self.init(sign: .plus, magnitude: bigUInt)
            } else {
                guard let bigInt = BigInt(stringValue) else {
                    throw DecodingError.dataCorruptedError(in: container, debugDescription: "Invalid decimal BigInt string")
                }
                self = bigInt
            }
        } else {
            var container = try decoder.unkeyedContainer()

            let sign: BigInt.Sign
            switch try container.decode(String.self) {
            case "+":
                sign = .plus

            case "-":
                sign = .minus

            default:
                throw DecodingError.dataCorrupted(
                    .init(
                        codingPath: container.codingPath,
                        debugDescription: "Invalid big integer sign"
                    )
                )
            }

            let words = try [UInt](count: container.count?.advanced(by: -1)) { () -> UInt64? in
                guard !container.isAtEnd else { return nil }
                return try container.decode(UInt64.self)
            }
            let magnitude = BigUInt(words: words)

            self.init(sign: sign, magnitude: magnitude)
        }
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.unkeyedContainer()
        try container.encode(sign == .plus ? "+" : "-")
        let units = Units(of: UInt64.self, self.magnitude.words)
        if units.isEmpty {
            try container.encode(0 as UInt64)
        } else {
            try container.encode(contentsOf: units)
        }
    }
}
