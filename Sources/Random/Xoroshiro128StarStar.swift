// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Copyright (c) 2026 The bare-swift Project Authors.

/// The xoroshiro128** generator: 128 bits of state, period 2^128 − 1, not
/// cryptographic.
///
/// Translated from rand_xoshiro's `Xoroshiro128StarStar` (Blackman and Vigna's
/// `xoroshiro128starstar.c`). An all-zero seed is replaced by `init(seed: 0)`, as upstream.
public struct Xoroshiro128StarStar: SeedableGenerator {
    public static let seedByteCount = 16

    var state: Xoroshiro128State

    public init(seed: UInt64) {
        state = Xoroshiro128State(Xoshiro256State.words(fromSeed: seed, count: 2), plusPlus: false)
    }

    public init(seedBytes: some Collection<UInt8>) throws(RandomError) {
        try checkSeed(seedBytes, Self.seedByteCount)
        let words = seedBytes.allSatisfy({ $0 == 0 })
            ? Xoshiro256State.words(fromSeed: 0, count: 2)
            : readLittleEndianWords(seedBytes, count: 2)
        state = Xoroshiro128State(words, plusPlus: false)
    }

    public mutating func next() -> UInt64 {
        let result = rotl(state.s0 &* 5, 7) &* 9
        state.step()
        return result
    }

    /// The upper 32 bits of ``next()``.
    public mutating func next32() -> UInt32 {
        UInt32(truncatingIfNeeded: next() >> 32)
    }

    /// Advance by 2^64 calls to ``next()``.
    public mutating func jump() {
        state.jump([0xdf90_0294_d8f5_54a5, 0x1708_65df_4b32_01fc])
    }

    /// Advance by 2^96 calls to ``next()``.
    public mutating func longJump() {
        state.jump([0xd2a9_8b26_625e_ee7b, 0xdddf_9b10_90aa_7ac1])
    }
}
