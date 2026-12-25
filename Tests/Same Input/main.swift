Same(
    make: Value.init,
    show: \.show,
    operations: [
        ("make and compare", Operations.form),
        ("add and subtract", Operations.sums),
        ("multiply", Operations.products),
        ("divide", Operations.quotients),
        ("raise to a power", Operations.powers),
        ("greatest common divisor and inverse", Operations.divisors),
        ("square root", Operations.roots),
        ("test for a prime", Operations.primes),
        ("operate on bits", Operations.bits),
        ("shift", Operations.shifts),
        ("convert to and from integers", Operations.integers),
        ("convert to and from floating point", Operations.floats),
        ("convert to and from Decimal", Operations.decimals),
        ("write as text", Operations.text),
        ("read from text", Operations.reading),
        ("convert to and from bytes", Operations.bytes),
        ("encode and decode", Operations.codable),
        ("make random values", Operations.random),
    ]
).run()
