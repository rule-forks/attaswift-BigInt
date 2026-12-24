//
//  Comparable.swift
//  BigInt
//
//  Created by Károly Lőrentey on 2016-01-03.
//  Copyright © 2016-2017 Károly Lőrentey.
//

extension BigInt: Comparable {
    public static func == (a: BigInt, b: BigInt) -> Bool {
        return a.sign == b.sign && a.magnitude == b.magnitude
    }

    public static func < (a: BigInt, b: BigInt) -> Bool {
        switch (a.sign, b.sign) {
        case (.plus, .plus):
            return a.magnitude < b.magnitude

        case (.plus, .minus):
            return false

        case (.minus, .plus):
            return true

        case (.minus, .minus):
            return a.magnitude > b.magnitude
        }
    }
}
