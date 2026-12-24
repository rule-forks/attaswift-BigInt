//
//  Multiplication.swift
//  BigInt
//
//  Created by Károly Lőrentey on 2016-01-03.
//  Copyright © 2016-2017 Károly Lőrentey.
//

internal import Integer

extension BigUInt {
    public mutating func multiply(byWord y: Word) {
        guard y != 0 else {
            self = 0
            return
        }
        guard y != 1 else { return }
        var carry: Word = 0
        let c = self.count
        for i in 0..<c {
            let (h, l) = self[i].multipliedFullWidth(by: y)
            let (low, o) = l.addingReportingOverflow(carry)
            self[i] = low
            carry = (o ? h + 1 : h)
        }
        self[c] = carry
    }

    public func multiplied(byWord y: Word) -> BigUInt {
        var r = self
        r.multiply(byWord: y)
        return r
    }

    public mutating func multiplyAndAdd(_ x: BigUInt, _ y: Word, shiftedBy shift: Int = 0) {
        precondition(shift >= 0)
        guard y != 0 && x.count > 0 else { return }
        guard y != 1 else {
            self.add(x, shiftedBy: shift)
            return
        }
        var mulCarry: Word = 0
        var addCarry = false
        let xc = x.count
        var xi = 0
        while xi < xc || addCarry || mulCarry > 0 {
            let (h, l) = x[xi].multipliedFullWidth(by: y)
            let (low, o) = l.addingReportingOverflow(mulCarry)
            mulCarry = (o ? h + 1 : h)

            let ai = shift + xi
            let (sum1, so1) = self[ai].addingReportingOverflow(low)
            if addCarry {
                let (sum2, so2) = sum1.addingReportingOverflow(1)
                self[ai] = sum2
                addCarry = so1 || so2
            } else {
                self[ai] = sum1
                addCarry = so1
            }
            xi += 1
        }
    }

    public func multiplied(by y: BigUInt) -> BigUInt {
        return self * y
    }

    public static let directMultiplicationLimit: Int = 1024

    public static func * (x: BigUInt, y: BigUInt) -> BigUInt {
        if y.count <= 1 { return x.multiplied(byWord: y[0]) }
        if x.count <= 1 { return y.multiplied(byWord: x[0]) }
        return BigUInt(Integer.Natural(x) * Integer.Natural(y))
    }

    public static func *= (a: inout BigUInt, b: BigUInt) {
        a = a * b
    }
}
