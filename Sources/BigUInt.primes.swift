//
//  Prime Test.swift
//  BigInt
//
//  Created by Károly Lőrentey on 2016-01-04.
//  Copyright © 2016-2017 Károly Lőrentey.
//

internal import Integer

extension BigUInt {
    private static let primes: [Word] = [2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37, 41]

    public func isStrongProbablePrime(_ base: BigUInt) -> Bool {
        precondition(base > (1 as BigUInt))
        precondition(self > (0 as BigUInt))
        let dec = self - 1

        let r = dec.trailingZeroBitCount
        let d = dec >> r

        var test = base.power(d, modulus: self)
        if test == 1 || test == dec { return true }

        if r > 0 {
            for _ in 1..<r {
                test = test * test % self
                if test == 1 { return false }
                if test == dec { return true }
            }
        }
        return false
    }

    public func isPrime(rounds: Int = 10) -> Bool {
        let value = Integer.Natural(self)
        if value < Integer.Primality.bound { return value.primality == .prime }
        guard BigUInt.primes.allSatisfy({ !(self % BigUInt($0)).isZero }) else { return false }
        let bases = (0..<rounds).lazy.map { _ in
            Integer.Natural(BigUInt.randomInteger(lessThan: self - 2) + 2)
        }
        return value.primality(bases: bases) != .rejected
    }
}
