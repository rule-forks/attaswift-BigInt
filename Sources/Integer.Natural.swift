internal import Integer

extension Integer.Natural {
    internal init(_ value: BigUInt) {
        self.init(words: value.words)
    }

    internal func divided(by divisor: Self) -> (quotient: Self, remainder: Self) {
        do throws(Integer.Error) {
            return try quotientAndRemainder(dividingBy: divisor)
        } catch {
            preconditionFailure("Division by zero")
        }
    }

    internal func raised(to exponent: Int) -> Self {
        do throws(Integer.Error) {
            return try power(exponent)
        } catch {
            preconditionFailure("Negative exponent")
        }
    }

    internal func raised(to exponent: Self, modulo modulus: Self) -> Self {
        do throws(Integer.Error) {
            return try power(exponent, modulo: modulus)
        } catch {
            preconditionFailure("Division by zero")
        }
    }

    internal func inverted(modulo modulus: Self) -> Self? {
        do throws(Integer.Error) {
            return try inverse(modulo: modulus)
        } catch {
            preconditionFailure("Division by zero")
        }
    }
}
