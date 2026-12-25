import BigInt

// What one input holds. Values are made as words, without the arithmetic under test.
struct Value {
    var words: [UInt]
    var other: [UInt]
    var third: [UInt]
    var negative: Bool
    var otherNegative: Bool
    var thirdNegative: Bool
    var word: UInt
    var shift: Int
    var exponent: Int
    var radix: Int
    var text: String
    var bytes: [UInt8]
    var floating: Double
    var width: Int
    var seed: UInt64

    var a: BigUInt { BigUInt(words: words) }
    var b: BigUInt { BigUInt(words: other) }
    var c: BigUInt { BigUInt(words: third) }
    var x: BigInt { BigInt(sign: negative ? .minus : .plus, magnitude: a) }
    var y: BigInt { BigInt(sign: otherNegative ? .minus : .plus, magnitude: b) }
    var z: BigInt { BigInt(sign: thirdNegative ? .minus : .plus, magnitude: c) }

    var show: String {
        let parts = [words, other, third].map { $0.map { String($0, radix: 16) }.joined(separator: ",") }
        return "a \(negative ? "-" : "+")[\(parts[0].prefix(400))] b \(otherNegative ? "-" : "+")[\(parts[1].prefix(400))] "
            + "c \(thirdNegative ? "-" : "+")[\(parts[2].prefix(400))] width \(width) word \(word) shift \(shift) "
            + "exponent \(exponent) radix \(radix) text \(text.prefix(200).debugDescription) bytes \(bytes.prefix(40)) "
            + "floating \(floating) seed \(seed)"
    }

    init(_ random: inout Random) {
        width = Self.width(&random)
        words = Self.words(&random, width: width)
        other = Self.words(&random, width: random.chance(50) ? width : random.number(1...max(1, random.chance(80) ? width : Self.width(&random))))
        if random.chance(5) { other = words }
        if random.chance(5) { other = [] }
        third = Self.words(&random, width: random.number(1...(random.chance(90) ? 200 : 2000)))
        negative = random.chance(50)
        otherNegative = random.chance(50)
        thirdNegative = random.chance(50)
        word = Self.word(&random)
        shift = random.chance(50) ? random.number(-70...200) : random.pick([0, 1, 63, 64, 65, 127, 128, 129, -64, width, width - 1, width + 1, -width])
        exponent = random.number(0...(random.chance(80) ? 12 : 100))
        radix = random.number(2...35)
        text = Self.text(&random, radix: radix, width: width)
        bytes = (0..<random.number(0...(random.chance(90) ? 40 : 2000))).map { _ in
            UInt8(truncatingIfNeeded: random.chance(30) ? (random.chance(50) ? 0 : 255) : random.next())
        }
        floating = Self.floating(&random)
        seed = random.next()
    }

    static func width(_ random: inout Random) -> Int {
        switch random.number(1...100) {
        case ...30: random.number(1...64)
        case ...45: random.number(65...192)
        case ...75: random.number(193...1500)
        case ...92: random.number(1501...8000)
        case ...98: random.number(8001...30_000)
        default: random.number(30_001...100_000)
        }
    }

    static func word(_ random: inout Random) -> UInt {
        switch random.number(0...5) {
        case 0: 0
        case 1: 1
        case 2: UInt.max
        case 3: 1 << UInt(random.number(0...63))
        case 4: UInt(random.number(2...1000))
        default: UInt(random.next())
        }
    }

    // A value of exactly `width` bits (or zero, now and then), with random bits, long runs, or an edge form.
    static func words(_ random: inout Random, width: Int) -> [UInt] {
        if random.chance(3) { return [] }
        let count = (width + 63) / 64
        var words = [UInt](repeating: 0, count: count)
        switch random.number(0...5) {
        case 0, 1:
            for index in words.indices { words[index] = UInt(random.next()) }
        case 2:
            // Long runs of zeros and ones.
            var bit = 0
            var one = random.chance(50)
            while bit < width {
                let run = random.number(1...(random.chance(50) ? 70 : max(70, width / 2)))
                if one {
                    for index in bit..<min(width, bit + run) { words[index / 64] |= 1 << UInt(index % 64) }
                }
                bit += run
                one.toggle()
            }
        case 3:
            for index in words.indices { words[index] = .max }
        case 4:
            // A power of two, or one above it.
            if random.chance(50) { words[0] = 1 }
        default:
            for index in words.indices { words[index] = Self.word(&random) }
        }
        let top = (width - 1) % 64
        words[count - 1] &= UInt.max >> UInt(63 - top)
        words[count - 1] |= 1 << UInt(top)
        return words
    }

    static func text(_ random: inout Random, radix: Int, width: Int) -> String {
        let digits = Array("0123456789abcdefghijklmnopqrstuvwxyz".unicodeScalars)
        let length = random.chance(10) ? random.number(0...3) : max(1, width / max(1, Int.bitWidth - radix.leadingZeroBitCount - 1))
        var text = String.UnicodeScalarView()
        if random.chance(30) { text.append(random.pick(["-", "+"])) }
        if random.chance(5) { text.append(random.pick(["-", "+"])) }
        if random.chance(10) { for _ in 0..<random.number(1...80) { text.append("0") } }
        for _ in 0..<min(length, 30_000) {
            var digit = digits[random.number(0...(radix - 1))]
            if random.chance(20), digit >= "a" { digit = Unicode.Scalar(digit.value - 32)! }
            text.append(digit)
        }
        if random.chance(10), !text.isEmpty {
            let bad: [Unicode.Scalar] = [" ", "-", "+", "_", ".", "z", "é", "١", "\u{FF11}", "x", "\n"]
            var scalars = Array(text)
            scalars[random.number(0...(scalars.count - 1))] = random.pick(bad)
            text = String.UnicodeScalarView(scalars)
        }
        if random.chance(5) { return "0x" + String(text) }
        return String(text)
    }

    static func floating(_ random: inout Random) -> Double {
        switch random.number(0...4) {
        case 0: random.pick([0, -0.0, 0.5, -0.5, 1, -1, 1.5, 9007199254740993, 1.8446744073709552e19, 1e300, .greatestFiniteMagnitude, .infinity, -.infinity, .nan, 5e-324])
        case 1: Double(random.number(-1_000_000...1_000_000)) / Double(random.pick([1, 2, 3, 1000]))
        case 2: Double(bitPattern: random.next())
        default: (random.chance(30) ? -1 : 1) * Double(random.next()) * Double(sign: .plus, exponent: random.number(0...900), significand: 1)
        }
    }
}
