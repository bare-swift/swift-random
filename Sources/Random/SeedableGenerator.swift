// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Copyright (c) 2026 The bare-swift Project Authors.

/// A deterministic random number generator that can be created from a seed,
/// mirroring rand_core's `RngCore` + `SeedableRng`.
///
/// Every generator in this module conforms, and so works anywhere the
/// standard library takes a `RandomNumberGenerator`:
///
/// ```swift
/// var rng = Xoshiro256StarStar(seed: 42)
/// let roll = Int.random(in: 1...6, using: &rng)
/// ```
///
/// None of these generators is suitable for cryptography. Use
/// `SystemRandomNumberGenerator` for secrets.
public protocol SeedableGenerator: RandomNumberGenerator, Sendable, Hashable {
    /// The number of seed bytes `init(seedBytes:)` takes.
    static var seedByteCount: Int { get }

    /// Create a generator from exactly ``seedByteCount`` bytes, read as
    /// little-endian 64-bit words (rand_core `from_seed`).
    ///
    /// - Throws: ``RandomError/invalidSeedLength(expected:actual:)``.
    init(seedBytes: some Collection<UInt8>) throws(RandomError)

    /// Create a generator from a 64-bit seed (rand_core `seed_from_u64`).
    /// The xoshiro family expands the seed with ``SplitMix64``.
    init(seed: UInt64)

    /// The next 32 random bits (rand_core `next_u32`).
    mutating func next32() -> UInt32
}

extension SeedableGenerator {
    /// Create a generator seeded from the operating system's entropy source,
    /// through `SystemRandomNumberGenerator` (rand_core `from_entropy`).
    public init() {
        var system = SystemRandomNumberGenerator()
        var seed: [UInt8] = []
        seed.reserveCapacity(Self.seedByteCount)
        while seed.count < Self.seedByteCount {
            var word = system.next()
            for _ in 0..<8 where seed.count < Self.seedByteCount {
                seed.append(UInt8(truncatingIfNeeded: word))
                word >>= 8
            }
        }
        do {
            try self.init(seedBytes: seed)
        } catch {
            preconditionFailure("seed length mismatch: \(error)")
        }
    }

    /// Fill `buffer` with random bytes, exactly as rand_core's
    /// `fill_bytes_via_next`: whole little-endian `next()` words, then for a
    /// tail of 5–7 bytes one more `next()`, and for 1–4 bytes one `next32()`.
    public mutating func fill(_ buffer: inout [UInt8]) {
        var i = 0
        while buffer.count - i >= 8 {
            var word = next()
            for k in 0..<8 {
                buffer[i + k] = UInt8(truncatingIfNeeded: word)
                word >>= 8
            }
            i += 8
        }
        let tail = buffer.count - i
        if tail > 4 {
            var word = next()
            for k in 0..<tail {
                buffer[i + k] = UInt8(truncatingIfNeeded: word)
                word >>= 8
            }
        } else if tail > 0 {
            var word = next32()
            for k in 0..<tail {
                buffer[i + k] = UInt8(truncatingIfNeeded: word)
                word >>= 8
            }
        }
    }

    /// `count` random bytes, produced as by ``fill(_:)``.
    public mutating func bytes(count: Int) -> [UInt8] {
        var out = [UInt8](repeating: 0, count: count)
        fill(&out)
        return out
    }
}

@inline(__always)
func readLittleEndianWords(_ bytes: some Collection<UInt8>, count: Int) -> [UInt64] {
    var words = [UInt64](repeating: 0, count: count)
    for (i, b) in bytes.enumerated() {
        words[i / 8] |= UInt64(b) << UInt64(8 * (i % 8))
    }
    return words
}

@inline(__always)
func checkSeed(_ bytes: some Collection<UInt8>, _ expected: Int) throws(RandomError) {
    if bytes.count != expected {
        throw .invalidSeedLength(expected: expected, actual: bytes.count)
    }
}

@inline(__always)
func rotl(_ x: UInt64, _ k: UInt64) -> UInt64 {
    (x << k) | (x >> (64 - k))
}
