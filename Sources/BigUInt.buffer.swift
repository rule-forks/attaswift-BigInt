//
//  Data Conversion.swift
//  BigInt
//
//  Created by Károly Lőrentey on 2016-01-04.
//  Copyright © 2016-2017 Károly Lőrentey.
//

internal import Integer

#if canImport(Foundation)
    public import Foundation
#endif

extension BigUInt {
    @unsafe public init(_ buffer: UnsafeRawBufferPointer) {
        unsafe self.init(Integer.Natural(bigEndian: buffer))
    }

    @unsafe public func serializeToBuffer() -> UnsafeRawBufferPointer {
        unsafe BigUInt.buffer(of: Integer.Natural(self).bytes)
    }

    internal static func buffer(of bytes: [UInt8]) -> UnsafeRawBufferPointer {
        let buffer = UnsafeMutableRawBufferPointer.allocate(byteCount: bytes.count, alignment: 8)
        unsafe buffer.copyBytes(from: bytes)
        return UnsafeRawBufferPointer(buffer)
    }

    #if canImport(Foundation)
        public init(_ data: Data) {
            self.init(Integer.Natural(bigEndian: data))
        }

        public func serialize() -> Data {
            Data(Integer.Natural(self).bytes)
        }
    #endif
}
