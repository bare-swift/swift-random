// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Copyright (c) 2026 The bare-swift Project Authors.

/// The xoroshiro128++ generator: 128 bits of state, period 2^128 − 1, not
/// cryptographic.
///
/// Translated from rand_xoshiro's `Xoroshiro128PlusPlus` (Blackman and Vigna's
/// `xoroshiro128plusplus.c`). An all-zero seed is replaced by `init(seed: 0)`, as upstream.
public struct Xoroshiro128PlusPlus: SeedableGenerator {
    public static let seedByteCount = 16

    var state: Xoroshiro128State

    public init(seed: UInt64) {
        state = Xoroshiro128State(Xoshiro256State.words(fromSeed: seed, count: 2), plusPlus: true)
    }

    public init(seedBytes: some Collection<UInt8>) throws(RandomError) {
        try checkSeed(seedBytes, Self.seedByteCount)
        let words = seedBytes.allSatisfy({ $0 == 0 })
            ? Xoshiro256State.words(fromSeed: 0, count: 2)
            : readLittleEndianWords(seedBytes, count: 2)
        state = Xoroshiro128State(words, plusPlus: true)
    }

    public mutating func next() -> UInt64 {
        let result = rotl(state.s0 &+ state.s1, 17) &+ state.s0
        state.step()
        return result
    }

    /// The upper 32 bits of ``next()``.
    public mutating func next32() -> UInt32 {
        UInt32(truncatingIfNeeded: next() >> 32)
    }

    /// Advance by 2^64 calls to ``next()``.
    public mutating func jump() {
        state.jump([0x2bd7_a6a6_e99c_2ddc, 0x0992_ccaf_6a6f_ca05])
    }

    /// Advance by 2^96 calls to ``next()``.
    public mutating func longJump() {
        state.jump([0x360f_d5f2_cf8d_5d99, 0x9c6e_6877_736c_46e3])
    }
}
