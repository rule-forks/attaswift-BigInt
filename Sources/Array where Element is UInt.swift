//
//  Words and Bits.swift
//  BigInt
//
//  Created by Károly Lőrentey on 2017-08-11.
//  Copyright © 2016-2017 Károly Lőrentey.
//

extension Array where Element == UInt {
    mutating func twosComplement() {
        var increment = true
        for i in 0..<self.count {
            if increment {
                (self[i], increment) = (~self[i]).addingReportingOverflow(1)
            } else {
                self[i] = ~self[i]
            }
        }
    }
}
