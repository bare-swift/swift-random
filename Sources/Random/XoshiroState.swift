// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Copyright (c) 2026 The bare-swift Project Authors.

/// Internal: the xoshiro256 state transition and jump, shared by the three
/// xoshiro256 scramblers (rand_xoshiro `impl_xoshiro_u64!` / `impl_jump!`).
struct Xoshiro256State: Sendable, Hashable {
    var s0: UInt64, s1: UInt64, s2: UInt64, s3: UInt64

    init(_ w: [UInt64]) {
        (s0, s1, s2, s3) = (w[0], w[1], w[2], w[3])
    }

    @inline(__always)
    mutating func step() {
        let t = s1 << 17
        s2 ^= s0
        s3 ^= s1
        s1 ^= s2
        s0 ^= s3
        s2 ^= t
        s3 = rotl(s3, 45)
    }

    mutating func jump(_ table: [UInt64]) {
        var a: UInt64 = 0, b: UInt64 = 0, c: UInt64 = 0, d: UInt64 = 0
        for j in table {
            for bit in 0..<64 {
                if j & (1 << UInt64(bit)) != 0 {
                    a ^= s0; b ^= s1; c ^= s2; d ^= s3
                }
                step()
            }
        }
        (s0, s1, s2, s3) = (a, b, c, d)
    }

    static let jumpTable: [UInt64] = [
        0x180e_c6d3_3cfd_0aba, 0xd5a6_1266_f0c9_392c,
        0xa958_2618_e03f_c9aa, 0x39ab_dc45_29b1_661c,
    ]
    static let longJumpTable: [UInt64] = [
        0x76e1_5d3e_fefd_cbbf, 0xc500_4e44_1c52_2fb3,
        0x7771_0069_854e_e241, 0x3910_9bb0_2acb_e635,
    ]

    /// Seed words from a 64-bit seed via SplitMix64 (rand_xoshiro `from_splitmix!`).
    static func words(fromSeed seed: UInt64, count: Int) -> [UInt64] {
        var sm = SplitMix64(seed: seed)
        return (0..<count).map { _ in sm.next() }
    }
}

/// Internal: the xoroshiro128 state transition and jump. The `++` scrambler
/// uses rotation constants (49, 21, 28); `**` and `+` use (24, 16, 37).
struct Xoroshiro128State: Sendable, Hashable {
    var s0: UInt64, s1: UInt64
    let a: UInt64, b: UInt64, c: UInt64

    init(_ w: [UInt64], plusPlus: Bool) {
        (s0, s1) = (w[0], w[1])
        (a, b, c) = plusPlus ? (49, 21, 28) : (24, 16, 37)
    }

    @inline(__always)
    mutating func step() {
        let x = s1 ^ s0
        s0 = rotl(s0, a) ^ x ^ (x << b)
        s1 = rotl(x, c)
    }

    mutating func jump(_ table: [UInt64]) {
        var x: UInt64 = 0, y: UInt64 = 0
        for j in table {
            for bit in 0..<64 {
                if j & (1 << UInt64(bit)) != 0 {
                    x ^= s0; y ^= s1
                }
                step()
            }
        }
        (s0, s1) = (x, y)
    }
}
