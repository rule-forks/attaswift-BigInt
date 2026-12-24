//
//  Strideable.swift
//  BigInt
//
//  Created by Károly Lőrentey on 2017-08-11.
//  Copyright © 2016-2017 Károly Lőrentey.
//

extension BigUInt: Strideable {
    public typealias Stride = BigInt

    public func advanced(by n: BigInt) -> BigUInt {
        return n.sign == .minus ? self - n.magnitude : self + n.magnitude
    }

    public func distance(to other: BigUInt) -> BigInt {
        return BigInt(other) - BigInt(self)
    }
}
