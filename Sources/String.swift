//
//  String Conversion.swift
//  BigInt
//
//  Created by Károly Lőrentey on 2016-01-03.
//  Copyright © 2016-2017 Károly Lőrentey.
//

internal import Integer

extension String {
    public init(_ v: BigUInt) { self.init(v, radix: 10, uppercase: false) }

    public init(_ v: BigUInt, radix: Int, uppercase: Bool = false) {
        let text = Integer.Natural(v).description(radix: radix)
        self = uppercase ? text.uppercased() : text
    }

    public init(_ value: BigInt, radix: Int = 10, uppercase: Bool = false) {
        self = String(value.magnitude, radix: radix, uppercase: uppercase)
        if value.sign == .minus {
            self = "-" + self
        }
    }
}
