// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Copyright (c) 2026 The bare-swift Project Authors.

/// The xoshiro256+ generator: 256 bits of state, period 2^256 − 1, not
/// cryptographic. Its lowest bits are weak; prefer it only for
/// floating-point generation, as its authors recommend.
///
/// Translated from rand_xoshiro's `Xoshiro256Plus` (Blackman and Vigna's
/// `xoshiro256plus.c`). An all-zero seed is replaced by `init(seed: 0)`, as upstream.
public struct Xoshiro256Plus: SeedableGenerator {
    public static let seedByteCount = 32

    var state: Xoshiro256State

    public init(seed: UInt64) {
        state = Xoshiro256State(Xoshiro256State.words(fromSeed: seed, count: 4))
    }

    public init(seedBytes: some Collection<UInt8>) throws(RandomError) {
        try checkSeed(seedBytes, Self.seedByteCount)
        let words = seedBytes.allSatisfy({ $0 == 0 })
            ? Xoshiro256State.words(fromSeed: 0, count: 4)
            : readLittleEndianWords(seedBytes, count: 4)
        state = Xoshiro256State(words)
    }

    public mutating func next() -> UInt64 {
        let result = state.s0 &+ state.s3
        state.step()
        return result
    }

    /// The upper 32 bits of ``next()``; the low bits are weaker.
    public mutating func next32() -> UInt32 {
        UInt32(truncatingIfNeeded: next() >> 32)
    }

    /// Advance by 2^128 calls to ``next()``. Use it to give each of up to
    /// 2^128 parallel workers a non-overlapping stream.
    public mutating func jump() {
        state.jump(Xoshiro256State.jumpTable)
    }

    /// Advance by 2^192 calls to ``next()``.
    public mutating func longJump() {
        state.jump(Xoshiro256State.longJumpTable)
    }
}
