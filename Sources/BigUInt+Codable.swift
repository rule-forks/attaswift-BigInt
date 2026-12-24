//
//  Codable.swift
//  BigInt
//
//  Created by Károly Lőrentey on 2017-8-11.
//  Copyright © 2016-2017 Károly Lőrentey.
//

extension BigUInt: Codable {
    public init(from decoder: any Decoder) throws {
        let value = try BigInt(from: decoder)
        guard value.sign == .plus else {
            throw DecodingError.dataCorrupted(
                .init(
                    codingPath: decoder.codingPath,
                    debugDescription: "BigUInt cannot hold a negative value"
                )
            )
        }
        self = value.magnitude
    }

    public func encode(to encoder: any Encoder) throws {
        try BigInt(sign: .plus, magnitude: self).encode(to: encoder)
    }
}
