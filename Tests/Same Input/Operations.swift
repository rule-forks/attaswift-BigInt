import BigInt
import Foundation

// Every result as the words the value holds, so that no result is written by a function under test.
func written(_ value: BigUInt) -> String { value.words.map { String($0, radix: 16) }.joined(separator: ".") }
func written(_ value: BigInt) -> String { (value.sign == .minus ? "-" : "+") + written(value.magnitude) }
func written(_ value: BigUInt?) -> String { value.map { written($0) } ?? "nil" }
func written(_ value: BigInt?) -> String { value.map { written($0) } ?? "nil" }

private func lines(_ parts: [String]) -> String { parts.joined(separator: " ") }

enum Operations {
    static func form(_ v: Value) -> String {
        let (a, b, x, y) = (v.a, v.b, v.x, v.y)
        var out = [written(a), written(x), written(y), "\(a.isZero) \(x.isZero) \(BigUInt.isSigned) \(BigInt.isSigned)"]
        out += [written(a.signum()), written(x.signum()), written(x.magnitude), "\(x.sign == .minus)"]
        out += ["\(a == b) \(a < b) \(a > b) \(x == y) \(x < y) \(BigUInt.compare(a, b)) \(a == a) \(x.hashValue == x.hashValue)"]
        out += ["\(a.hashValue == BigUInt(words: v.words + [0, 0]).hashValue)"]
        out += ["\(a.bitWidth) \(a.leadingZeroBitCount) \(a.trailingZeroBitCount) \(x.bitWidth) \(x.trailingZeroBitCount)"]
        out += (0..<8).map { "\(a[bitAt: $0 * max(1, v.width / 8)])" }
        out += ["\(a.words.count) \(x.words.count)", x.words.map { String($0, radix: 16) }.joined(separator: ".")]
        out += [written(BigInt(words: x.words)), written(BigUInt(words: a.words))]
        out += [written(x.advanced(by: y)), written(a.distance(to: b)), written(x.distance(to: y))]
        // An unsigned value cannot step below zero.
        if y.sign == .plus || b <= a { out.append(written(a.advanced(by: y))) }
        var negated = x
        negated.negate()
        out += [written(negated), written(-x)]
        return lines(out)
    }

    static func sums(_ v: Value) -> String {
        let (a, b, x, y) = (v.a, v.b, v.x, v.y)
        let (large, small) = a < b ? (b, a) : (a, b)
        var out = [written(a + b), written(x + y), written(x - y), written(large - small)]
        var sum = a
        sum += b
        var total = x
        total += y
        var rest = x
        rest -= y
        var less = large
        less -= small
        out += [written(sum), written(total), written(rest), written(less)]
        let shift = abs(v.shift) % 5
        let over = a.subtractingReportingOverflow(b)
        out += [written(over.partialValue), "\(over.overflow)"]
        let shifted = a.subtractingReportingOverflow(b, shiftedBy: shift)
        out += [written(shifted.partialValue), "\(shifted.overflow)"]
        var target = a
        out += ["\(target.subtractReportingOverflow(b, shiftedBy: shift))", written(target)]
        let high = large << (shift * 64)
        out += [written(high.subtracting(small, shiftedBy: shift))]
        var lower = high
        lower.subtract(small, shiftedBy: shift)
        out += [written(lower)]
        if !high.isZero {
            var one = high
            one.decrement(shiftedBy: min(shift, max(0, high.words.count - 1)))
            out += [written(one)]
        }
        return lines(out)
    }

    static func products(_ v: Value) -> String {
        let (a, b, x, y) = (v.a, v.b, v.x, v.y)
        var out = [written(a * b), written(x * y), written(a.multiplied(by: b)), written(a.multiplied(byWord: v.word))]
        var product = a
        product *= b
        var signed = x
        signed *= y
        var scaled = a
        scaled.multiply(byWord: v.word)
        var added = v.c
        added.multiplyAndAdd(a, v.word, shiftedBy: abs(v.shift) % 5)
        out += [written(product), written(signed), written(scaled), written(added), "\(BigUInt.directMultiplicationLimit)"]
        out += [written(a * a), written(x * v.z)]
        return lines(out)
    }

    static func quotients(_ v: Value) -> String {
        let (a, b, c, x, y, z) = (v.a, v.b, v.c, v.x, v.y, v.z)
        var out: [String] = []
        for divisor in [b, c, BigUInt(v.word), BigUInt(words: Array(v.other.suffix(v.other.count / 2)))] where !divisor.isZero {
            let both = a.quotientAndRemainder(dividingBy: divisor)
            out += [written(both.quotient), written(both.remainder), written(a / divisor), written(a % divisor)]
            var quotient = a
            quotient /= divisor
            var remainder = a
            remainder %= divisor
            out += [written(quotient), written(remainder)]
        }
        for divisor in [y, z] where !divisor.isZero {
            let both = x.quotientAndRemainder(dividingBy: divisor)
            out += [written(both.quotient), written(both.remainder), written(x / divisor), written(x % divisor), written(x.modulus(divisor))]
            var quotient = x
            quotient /= divisor
            var remainder = x
            remainder %= divisor
            out += [written(quotient), written(remainder)]
        }
        return lines(out)
    }

    static func powers(_ v: Value) -> String {
        let (a, c, x, z) = (v.a, v.c, v.x, v.z)
        var out: [String] = []
        let exponent = min(v.exponent, 100_000 / max(1, a.bitWidth))
        out += [written(a.power(exponent)), written(x.power(exponent))]
        // Modular powers cost the square of the modulus for each bit of the exponent, so both are bounded.
        let modulus = BigUInt(words: Array(v.other.prefix(32)))
        if !modulus.isZero {
            let small = BigUInt(words: Array(v.third.prefix(4)))
            out += [written(a.power(small, modulus: modulus)), written(x.power(BigInt(small), modulus: BigInt(sign: v.otherNegative ? .minus : .plus, magnitude: modulus)))]
            out += [written(a.power(c, modulus: BigUInt(v.word | 1)))]
            // A negative power of zero is a trap in the original.
            if !(z < 0 && x.isZero) { out.append(written(x.power(z, modulus: BigInt(v.word | 1)))) }
        }
        return lines(out)
    }

    static func divisors(_ v: Value) -> String {
        // The original's steps grow with the square of the width; long values only take part now and then.
        let limit = v.seed % 16 == 0 ? Int.max : 500
        let (a, b) = (BigUInt(words: Array(v.words.prefix(limit))), BigUInt(words: Array(v.other.prefix(limit))))
        let (x, y) = (BigInt(sign: v.x.sign, magnitude: a), BigInt(sign: v.y.sign, magnitude: b))
        var out = [written(a.greatestCommonDivisor(with: b)), written(x.greatestCommonDivisor(with: y))]
        out += [written(a.greatestCommonDivisor(with: v.c)), written(x.greatestCommonDivisor(with: v.z))]
        if b > 1 { out += [written(a.inverse(b)), written(x.inverse(y))] }
        if v.c > 1 { out += [written(a.inverse(v.c))] }
        return lines(out)
    }

    static func roots(_ v: Value) -> String {
        lines([written(v.a.squareRoot()), written((v.a * v.a).squareRoot()), written(BigInt(v.a).squareRoot())])
    }

    static func primes(_ v: Value) -> String {
        // A test of a long value costs more than the run has time for.
        var words = Array(v.words.prefix(Int(v.seed % 4) + 1))
        if words.isEmpty { words = [UInt(v.seed % 1000)] }
        var candidate = BigUInt(words: words)
        if v.seed % 2 == 0 { candidate |= 1 }
        var out = ["\(candidate.isPrime())", "\(candidate.isPrime(rounds: 3))", "\(BigInt(candidate).isPrime())", "\(BigInt(sign: .minus, magnitude: candidate).isPrime())"]
        let known: [BigUInt] = [(1 << 89) - 1, (1 << 127) - 1, (1 << 61) - 1]
        let pick = known[Int(v.seed % 3)]
        out += ["\(pick.isPrime())", "\((pick * pick).isPrime())", "\((pick * candidate).isPrime())"]
        for base in [BigUInt(2), BigUInt(v.word % 1000 + 2), v.c + 2] where !candidate.isZero {
            out += ["\(candidate.isStrongProbablePrime(base))", "\(BigInt(candidate).isStrongProbablePrime(BigInt(base)))"]
        }
        return lines(out)
    }

    static func bits(_ v: Value) -> String {
        let (a, b, x, y) = (v.a, v.b, v.x, v.y)
        var out = [written(~a), written(~x)]
        var or = a, and = a, xor = a
        or |= b
        and &= b
        xor ^= b
        out += [written(or), written(and), written(xor), written(a | b), written(a & b), written(a ^ b)]
        var (first, second, third) = (x, x, x)
        out += [written(x & y), written(x | y), written(x ^ y)]
        first &= y
        second |= y
        third ^= y
        out += [written(first), written(second), written(third)]
        return lines(out)
    }

    static func shifts(_ v: Value) -> String {
        let (a, x) = (v.a, v.x)
        let shift = max(-100_000, min(100_000, v.shift))
        var out = [written(a << shift), written(a >> shift), written(x << shift), written(x >> shift)]
        var (left, right, signedLeft, signedRight) = (a, a, x, x)
        left <<= shift
        right >>= shift
        signedLeft <<= shift
        signedRight >>= shift
        out += [written(left), written(right), written(signedLeft), written(signedRight)]
        let by = BigInt(shift)
        out += [written(a << UInt8(truncatingIfNeeded: shift)), written(a >> Int8(truncatingIfNeeded: shift))]
        out += [written(x &<< by), written(x &>> by)]
        var (masked, unmasked) = (x, x)
        masked &<<= by
        unmasked &>>= by
        out += [written(masked), written(unmasked)]
        return lines(out)
    }

    static func integers(_ v: Value) -> String {
        let (a, x) = (v.a, v.x)
        let low = Int(bitPattern: v.word)
        var out = [written(BigUInt(v.word)), written(BigInt(v.word)), written(BigInt(low)), written(BigUInt(exactly: low))]
        out += [written(BigUInt(truncatingIfNeeded: low)), written(BigUInt(clamping: low)), written(BigInt(truncatingIfNeeded: low))]
        out += [written(BigInt(clamping: low)), written(BigInt(exactly: low)), written(BigInt(a)), written(BigUInt()), written(BigInt())]
        out += [written(BigUInt(truncatingIfNeeded: x)), written(BigUInt(clamping: x)), written(BigUInt(exactly: x))]
        out += [written(BigUInt(exactly: Int8(truncatingIfNeeded: low))), written(BigInt(Int128(low) &* Int128(low)))]
        out += ["\(Int(truncatingIfNeeded: x)) \(Int(clamping: x)) \(Int(exactly: x) as Int?) \(UInt(truncatingIfNeeded: a)) \(UInt(clamping: a))"]
        out += ["\(Int8(truncatingIfNeeded: x)) \(UInt8(clamping: a)) \(Int(exactly: a) as Int?) \(Int128(truncatingIfNeeded: x))"]
        out += ["\(Int(clamping: a))"]
        let literal: BigUInt = 18_446_744_073_709_551_615
        let negative: BigInt = -9_223_372_036_854_775_808
        out += [written(literal), written(negative)]
        return lines(out)
    }

    static func floats(_ v: Value) -> String {
        let (a, x, f) = (v.a, v.x, v.floating)
        var out = [written(BigUInt(exactly: f)), written(BigInt(exactly: f)), written(BigUInt(exactly: Float(f))), written(BigInt(exactly: Float(f)))]
        if f.isFinite {
            out += [written(BigInt(f))]
            if f > -1 { out += [written(BigUInt(f))] }
        }
        out += ["\(Double(a).bitPattern) \(Double(x).bitPattern) \(Float(a).bitPattern) \(Float(x).bitPattern)"]
        out += [written(BigUInt(exactly: Double(a).isFinite ? Double(a) : 0))]
        out += ["\(BigInt.Sign(f.sign) == .minus)"]
        return lines(out)
    }

    static func decimals(_ v: Value) -> String {
        let (a, x) = (v.a, v.x)
        var out = ["\(Decimal(a))", "\(Decimal(x))"]
        let digits = "\(v.word)" + String(repeating: "0", count: Int(v.seed % 30))
        let exponent = Int(v.seed % 60) - 30
        for text in [digits, "-" + digits, digits + "e\(exponent)", "-" + digits + "e\(exponent)", "0.\(v.word)"] {
            guard let decimal = Decimal(string: text) else { out.append("-"); continue }
            out += [written(BigUInt(exactly: decimal)), written(BigUInt(truncating: decimal))]
            out += [written(BigInt(exactly: decimal)), written(BigInt(truncating: decimal))]
        }
        out += [written(BigInt(exactly: Decimal.nan)), written(BigUInt(truncating: Decimal.greatestFiniteMagnitude))]
        return lines(out)
    }

    static func text(_ v: Value) -> String {
        let (a, x) = (v.a, v.x)
        // Every radix for short values; three for long ones.
        let radices = v.width <= 512 ? Array(2...36) : [v.radix, 10, 16]
        var out: [String] = []
        for radix in radices {
            out += [String(a, radix: radix), String(x, radix: radix), String(a, radix: radix, uppercase: true), String(x, radix: radix, uppercase: true)]
        }
        out += [String(a), String(x), a.description, x.description, a.debugDescription, x.debugDescription]
        out += ["\(a.playgroundDescription) \(x.playgroundDescription)", "\(a) \(x)"]
        return lines(out)
    }

    static func reading(_ v: Value) -> String {
        var out: [String] = []
        for radix in Set([v.radix, 2, 10, 16]).sorted() {
            out += [written(BigUInt(v.text, radix: radix)), written(BigInt(v.text, radix: radix)), written(BigInt(v.text.dropFirst(), radix: radix))]
        }
        out += [written(BigUInt(v.text)), written(BigInt(v.text))]
        let digits = String(v.word)
        out += [written(BigUInt(stringLiteral: digits)), written(BigInt(stringLiteral: "-" + digits))]
        out += [written(BigUInt(extendedGraphemeClusterLiteral: digits)), written(BigInt(extendedGraphemeClusterLiteral: digits))]
        let digit = UnicodeScalar(UInt8(48 + v.word % 10))
        out += [written(BigUInt(unicodeScalarLiteral: digit)), written(BigInt(unicodeScalarLiteral: digit))]
        return lines(out)
    }

    static func bytes(_ v: Value) -> String {
        let (a, x) = (v.a, v.x)
        let data = Data(v.bytes)
        var out = [written(BigUInt(data)), written(BigInt(data))]
        out += [a.serialize().base64EncodedString(), x.serialize().base64EncodedString()]
        out += [written(BigUInt(a.serialize())), written(BigInt(x.serialize()))]
        v.bytes.withUnsafeBytes { buffer in
            out += [written(BigUInt(buffer)), written(BigInt(buffer))]
        }
        for buffer in [a.serializeToBuffer(), x.serializeToBuffer()] {
            out.append(Data(buffer).base64EncodedString())
            buffer.deallocate()
        }
        return lines(out)
    }

    static func codable(_ v: Value) throws -> String {
        let encoder = JSONEncoder()
        let decoder = JSONDecoder()
        let few = BigUInt(words: Array(v.words.prefix(64)))
        let signed = BigInt(sign: v.x.sign, magnitude: few)
        let first = String(decoding: try encoder.encode([few]), as: UTF8.self)
        let second = String(decoding: try encoder.encode([signed]), as: UTF8.self)
        var out = [first, second]
        out += try decoder.decode([BigUInt].self, from: Data(first.utf8)).map { written($0) }
        out += try decoder.decode([BigInt].self, from: Data(second.utf8)).map { written($0) }
        let quoted = String(decoding: try encoder.encode([String(v.text.prefix(200))]), as: UTF8.self)
        let words = v.third.prefix(5).map { "\($0)" }.joined(separator: ",")
        let sign = v.seed % 5 == 0 ? "?" : v.negative ? "-" : "+"
        for text in [quoted, "[[\"\(sign)\",\(words)]]", "[[\(words)]]", "[[]]", "[\(v.word)]", "[[\"\(sign)\"]]", "[\"0X\(String(v.word, radix: 16))\"]", "[null]", "[[1.5]]", "[[-1]]"] {
            let data = Data(text.utf8)
            do { out += try decoder.decode([BigUInt].self, from: data).map { written($0) } } catch { out.append(Self.named(error)) }
            do { out += try decoder.decode([BigInt].self, from: data).map { written($0) } } catch { out.append(Self.named(error)) }
        }
        return lines(out)
    }

    private static func named(_ error: any Error) -> String {
        guard case DecodingError.dataCorrupted(let context) = error else { return "refused \(type(of: error))" }
        return "refused \(context.debugDescription)"
    }

    static func random(_ v: Value) -> String {
        var generator = Random(seed: v.seed)
        let width = v.seed % 8 == 0 ? v.width : v.width % 512
        var out = [written(BigUInt.randomInteger(withMaximumWidth: width, using: &generator))]
        out += [written(BigUInt.randomInteger(withExactWidth: width, using: &generator))]
        let limit = v.a.isZero ? BigUInt(1) : v.a
        out += [written(BigUInt.randomInteger(lessThan: limit, using: &generator))]
        out += ["\(generator.next())"]
        // Without a generator of its own the value differs from run to run: only its width is compared.
        out += ["\(BigUInt.randomInteger(withExactWidth: width).bitWidth)", "\(BigUInt.randomInteger(withMaximumWidth: width).bitWidth <= width)"]
        out += ["\(BigUInt.randomInteger(lessThan: limit) < limit)"]
        return lines(out)
    }
}
