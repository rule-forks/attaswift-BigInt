//
//  Codable.swift
//  BigInt
//
//  Created by Károly Lőrentey on 2017-8-11.
//  Copyright © 2016-2017 Károly Lőrentey.
//

struct Units<Unit: FixedWidthInteger, Words: RandomAccessCollection>: RandomAccessCollection
where Words.Element: FixedWidthInteger, Words.Index == Int {
    let words: Words
    init(of type: Unit.Type, _ words: Words) {
        precondition(Word.bitWidth % Unit.bitWidth == 0 || Unit.bitWidth % Word.bitWidth == 0)
        self.words = words
    }
}

extension Units {
    typealias Word = Words.Element
    var count: Int { return (words.count * Word.bitWidth + Unit.bitWidth - 1) / Unit.bitWidth }
    var startIndex: Int { return 0 }
    var endIndex: Int { return count }
    subscript(_ index: Int) -> Unit {
        let index = count - 1 - index
        if Unit.bitWidth == Word.bitWidth {
            return Unit(words[index])
        } else if Unit.bitWidth > Word.bitWidth {
            let c = Unit.bitWidth / Word.bitWidth
            var unit: Unit = 0
            var j = 0
            for i in (c * index)..<Swift.min(c * (index + 1), words.endIndex) {
                unit |= Unit(words[i]) << j
                j += Word.bitWidth
            }
            return unit
        }
        let c = Word.bitWidth / Unit.bitWidth
        let i = index / c
        let j = index % c
        return Unit(truncatingIfNeeded: words[i] >> (j * Unit.bitWidth))
    }
}
