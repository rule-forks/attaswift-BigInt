//
//  Division.swift
//  BigInt
//
//  Created by Károly Lőrentey on 2016-01-03.
//  Copyright © 2016-2017 Károly Lőrentey.
//

internal import Integer

extension BigUInt {
    internal mutating func divide(byWord y: Word) -> Word {
        precondition(y > 0)
        if y == 1 { return 0 }

        var remainder: Word = 0
        for i in (0..<count).reversed() {
            let u = self[i]
            (self[i], remainder) = y.fastDividingFullWidth((remainder, u))
        }
        return remainder
    }

    static func divide(_ x: inout BigUInt, by y: inout BigUInt) {
        precondition(!y.isZero)
        if y.count == 1 {
            y = BigUInt(x.divide(byWord: y[0]))
            return
        }
        let result = Integer.Natural(x).divided(by: Integer.Natural(y))
        x = BigUInt(result.quotient)
        y = BigUInt(result.remainder)
    }

    mutating func formRemainder(dividingBy y: BigUInt, normalizedBy shift: Int) {
        self %= y >> shift
    }

    public func quotientAndRemainder(dividingBy y: BigUInt) -> (quotient: BigUInt, remainder: BigUInt) {
        var x = self
        var y = y
        BigUInt.divide(&x, by: &y)
        return (x, y)
    }

    public static func / (x: BigUInt, y: BigUInt) -> BigUInt {
        return x.quotientAndRemainder(dividingBy: y).quotient
    }

    public static func % (x: BigUInt, y: BigUInt) -> BigUInt {
        return x.quotientAndRemainder(dividingBy: y).remainder
    }

    public static func /= (x: inout BigUInt, y: BigUInt) {
        var y = y
        BigUInt.divide(&x, by: &y)
    }

    public static func %= (x: inout BigUInt, y: BigUInt) {
        x = x % y
    }
}
