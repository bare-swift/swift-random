// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Copyright (c) 2026 The bare-swift Project Authors.

/// The splitmix64 generator: 64 bits of state, very fast, not
/// cryptographic. Also used to expand 64-bit seeds for the xoshiro family.
///
/// Translated from rand_xoshiro's `SplitMix64` (Vigna's `splitmix64.c`;
/// `next32()` uses Stafford's "Mix4" finalizer from dsiutils).
public struct SplitMix64: SeedableGenerator {
    public static let seedByteCount = 8

    /// The current state.
    public private(set) var state: UInt64

    static let phi: UInt64 = 0x9e37_79b9_7f4a_7c15

    /// Create a generator whose state is `seed` (no zero-seed remapping).
    public init(seed: UInt64) {
        self.state = seed
    }

    public init(seedBytes: some Collection<UInt8>) throws(RandomError) {
        try checkSeed(seedBytes, Self.seedByteCount)
        self.state = readLittleEndianWords(seedBytes, count: 1)[0]
    }

    public mutating func next() -> UInt64 {
        state &+= Self.phi
        var z = state
        z = (z ^ (z >> 30)) &* 0xbf58_476d_1ce4_e5b9
        z = (z ^ (z >> 27)) &* 0x94d0_49bb_1331_11eb
        return z ^ (z >> 31)
    }

    public mutating func next32() -> UInt32 {
        state &+= Self.phi
        var z = state
        z = (z ^ (z >> 33)) &* 0x62A9_D9ED_7997_05F5
        z = (z ^ (z >> 28)) &* 0xCB24_D0A5_C88C_35B3
        return UInt32(truncatingIfNeeded: z >> 32)
    }
}
