//
//  Strideable.swift
//  BigInt
//
//  Created by Károly Lőrentey on 2017-08-11.
//  Copyright © 2016-2017 Károly Lőrentey.
//

extension BigInt: Strideable {
    public typealias Stride = BigInt

    public func advanced(by n: Stride) -> BigInt {
        return self + n
    }

    public func distance(to other: BigInt) -> Stride {
        return other - self
    }
}
