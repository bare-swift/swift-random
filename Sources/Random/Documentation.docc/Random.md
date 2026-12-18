# ``Random``

Seedable, deterministic, Foundation-free random number generators for Swift 6: SplitMix64 and the xoshiro / xoroshiro family.

## Overview

Every generator conforms to the standard library's `RandomNumberGenerator`, so it plugs into `Int.random(in:using:)`, `shuffle(using:)` and friends, and gives the same sequence for the same seed on every platform.

```swift
import Random

var rng = Xoshiro256PlusPlus(seed: 42)        // reproducible
let roll = Int.random(in: 1...6, using: &rng)

var worker2 = rng
worker2.jump()                                // non-overlapping stream

var fresh = Xoshiro256StarStar()              // seeded from OS entropy
let nonce = fresh.bytes(count: 12)
```

The outputs match the Rust crate `rand_xoshiro` bit for bit, including seeding from a `UInt64` and the jump functions.

> Important: None of these generators is cryptographically secure. Use `SystemRandomNumberGenerator` for keys, tokens and nonces that must be unpredictable.

## Topics

### Generators

- ``Xoshiro256PlusPlus``
- ``Xoshiro256StarStar``
- ``Xoshiro256Plus``
- ``Xoroshiro128PlusPlus``
- ``Xoroshiro128StarStar``
- ``Xoroshiro128Plus``
- ``SplitMix64``

### Seeding and bytes

- ``SeedableGenerator``

### Errors

- ``RandomError``
