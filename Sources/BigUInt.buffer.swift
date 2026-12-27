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
        let buffer = UnsafeMutableRawBufferPointer.allocate(byteCount: byteCount, alignment: 8)
        unsafe write(bigEndian: buffer)
        return UnsafeRawBufferPointer(buffer)
    }

    internal var byteCount: Int { (bitWidth + 7) / 8 }

    @unsafe internal func write(bigEndian buffer: UnsafeMutableRawBufferPointer) {
        let size = Word.bitWidth / 8
        for index in 0..<buffer.count {
            unsafe buffer[buffer.count - 1 - index] = UInt8(truncatingIfNeeded: self[index / size] >> (index % size * 8))
        }
    }

    #if canImport(Foundation)
        public init(_ data: Data) {
            self.init(Integer.Natural(bigEndian: data))
        }

        public func serialize() -> Data {
            let buffer = unsafe serializeToBuffer()
            defer { unsafe buffer.deallocate() }
            guard let bytes = buffer.baseAddress else { return Data() }
            return unsafe Data(bytes: bytes, count: buffer.count)
        }
    #endif
}
