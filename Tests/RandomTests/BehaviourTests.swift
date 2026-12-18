// SPDX-License-Identifier: Apache-2.0

import Testing
import Random

/// Behaviour that rand_xoshiro and rand_core define but do not pin with
/// vectors: `seed_from_u64` via SplitMix64, `jump` / `long_jump`, the
/// all-zero seed rule and `fill_bytes_via_next`. Expected values come from a
/// line-by-line model of the upstream code (see Tests/Vectors/EXCEPTIONS.md).
@Suite("Seeding, jumps and byte filling")
struct BehaviourTests {
    // (first three outputs of init(seed: 0), two after jump(), two after longJump())
    typealias Expect = ([UInt64], [UInt64], [UInt64])

    static func check<G: SeedableGenerator>(
        _ make: () -> G, jump: (inout G) -> Void, longJump: (inout G) -> Void, _ e: Expect
    ) {
        var g = make()
        #expect([g.next(), g.next(), g.next()] == e.0)
        g = make(); jump(&g)
        #expect([g.next(), g.next()] == e.1)
        g = make(); longJump(&g)
        #expect([g.next(), g.next()] == e.2)
    }

    @Test("Xoshiro256StarStar seed/jump")
    func x256ss() {
        Self.check({ Xoshiro256StarStar(seed: 0) }, jump: { $0.jump() }, longJump: { $0.longJump() }, (
            [11091344671253066420, 13793997310169335082, 1900383378846508768],
            [3990776330815198764, 6323160657905912999],
            [16646611690920163307, 5244713124615845251]))
    }

    @Test("Xoshiro256PlusPlus seed/jump")
    func x256pp() {
        Self.check({ Xoshiro256PlusPlus(seed: 0) }, jump: { $0.jump() }, longJump: { $0.longJump() }, (
            [5987356902031041503, 7051070477665621255, 6633766593972829180],
            [2380102097514288011, 9659173347347547888],
            [8109040853264599795, 17550884510526917868]))
    }

    @Test("Xoshiro256Plus seed/jump")
    func x256p() {
        Self.check({ Xoshiro256Plus(seed: 0) }, jump: { $0.jump() }, longJump: { $0.longJump() }, (
            [15757075719729598363, 3555206913761248309, 17994763647826544299],
            [12649505537813734653, 9614954040442580886],
            [18158260269899549447, 16021748318382618519]))
    }

    @Test("Xoroshiro128StarStar seed/jump")
    func x128ss() {
        Self.check({ Xoroshiro128StarStar(seed: 0) }, jump: { $0.jump() }, longJump: { $0.longJump() }, (
            [16053376993090331485, 7868822567099391496, 12331295923365717130],
            [11381480202552356791, 14401164635104171162],
            [12161223660102238578, 11978833696887442182]))
    }

    @Test("Xoroshiro128PlusPlus seed/jump")
    func x128pp() {
        Self.check({ Xoroshiro128PlusPlus(seed: 0) }, jump: { $0.jump() }, longJump: { $0.longJump() }, (
            [8027914721839836897, 13805533416164201645, 5256508173613850168],
            [11823798413412993068, 11902598613558781357],
            [2764402411342152284, 1127139345633950736]))
    }

    @Test("Xoroshiro128Plus seed/jump")
    func x128p() {
        Self.check({ Xoroshiro128Plus(seed: 0) }, jump: { $0.jump() }, longJump: { $0.longJump() }, (
            [5807750865143411619, 15566125504487773038, 15770483241666968547],
            [3271342745215803704, 15187999851615249164],
            [18057631336173191193, 5501116398446913011]))
    }

    @Test("an all-zero seed maps to init(seed: 0)")
    func zeroSeed() throws {
        var a = try Xoshiro256StarStar(seedBytes: [UInt8](repeating: 0, count: 32))
        var b = Xoshiro256StarStar(seed: 0)
        #expect(a.next() == b.next())
        var c = try Xoroshiro128Plus(seedBytes: [UInt8](repeating: 0, count: 16))
        var d = Xoroshiro128Plus(seed: 0)
        #expect(c.next() == d.next())
        #expect(a == b)
    }

    @Test("SplitMix64 seedBytes is little-endian")
    func splitMixSeedBytes() throws {
        let a = try SplitMix64(seedBytes: [0x0A, 0, 0, 0, 0, 0, 0, 0])
        #expect(a == SplitMix64(seed: 10))
        #expect(a.state == 10)
    }

    @Test("wrong seed length throws")
    func badSeed() {
        #expect(throws: RandomError.invalidSeedLength(expected: 32, actual: 31)) {
            try Xoshiro256StarStar(seedBytes: [UInt8](repeating: 1, count: 31))
        }
        #expect(throws: RandomError.invalidSeedLength(expected: 16, actual: 17)) {
            try Xoroshiro128PlusPlus(seedBytes: [UInt8](repeating: 1, count: 17))
        }
        #expect(throws: RandomError.invalidSeedLength(expected: 8, actual: 0)) {
            try SplitMix64(seedBytes: [UInt8]())
        }
    }

    @Test("fill follows fill_bytes_via_next")
    func fill() throws {
        var sm = SplitMix64(seed: 10)
        #expect(sm.bytes(count: 13) == [0xca, 0x2f, 0x58, 0x8a, 0xbe, 0x12, 0x87, 0x08, 0x46, 0xce, 0x26, 0x6e, 0x59])
        sm = SplitMix64(seed: 10)
        #expect(sm.bytes(count: 7) == [0xca, 0x2f, 0x58, 0x8a, 0xbe, 0x12, 0x87])
        var x = try Xoshiro256StarStar(seedBytes: [1, 0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0,
                                                    3, 0, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0] as [UInt8])
        #expect(x.bytes(count: 11) == [0x00, 0x2d, 0, 0, 0, 0, 0, 0, 0, 0, 0])
        #expect(sm.bytes(count: 0) == [])
    }

    @Test("works with stdlib random APIs")
    func stdlibInterop() {
        var a = Xoshiro256PlusPlus(seed: 7)
        var b = Xoshiro256PlusPlus(seed: 7)
        let xs = (0..<20).map { _ in Int.random(in: 1...6, using: &a) }
        let ys = (0..<20).map { _ in Int.random(in: 1...6, using: &b) }
        #expect(xs == ys)
        #expect(xs.allSatisfy { (1...6).contains($0) })
        var deck = Array(0..<10)
        deck.shuffle(using: &a)
        #expect(deck.sorted() == Array(0..<10))
    }

    @Test("entropy-seeded generators differ")
    func entropy() {
        var a = Xoshiro256StarStar()
        var b = Xoshiro256StarStar()
        #expect(a.next() != b.next() || a.next() != b.next())
    }

    @Test("next32 is the high half of next for the xoshiro family")
    func next32() {
        var a = Xoshiro256StarStar(seed: 3)
        var b = Xoshiro256StarStar(seed: 3)
        #expect(UInt64(a.next32()) == b.next() >> 32)
    }
}
