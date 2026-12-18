# swift-random

Seedable, deterministic, Foundation-free random number generators for Swift 6: SplitMix64, xoshiro256 (`++`, `**`, `+`) and xoroshiro128 (`++`, `**`, `+`), with jump functions for parallel streams.

Part of the [bare-swift](https://github.com/bare-swift) ecosystem.

## Install

```swift
.package(url: "https://github.com/bare-swift/swift-random.git", from: "0.1.0")
```

```swift
.product(name: "Random", package: "swift-random")
```

## Usage

```swift
import Random

// Reproducible: same seed, same sequence, on every platform.
var rng = Xoshiro256PlusPlus(seed: 42)
let roll = Int.random(in: 1...6, using: &rng)
var deck = Array(1...52)
deck.shuffle(using: &rng)

// Independent streams for parallel workers.
var worker = rng
worker.jump()   // 2^128 steps ahead

// Seeded from the OS (via SystemRandomNumberGenerator).
var fresh = Xoshiro256StarStar()
let bytes = fresh.bytes(count: 16)
```

These generators are fast and statistically strong, but **not cryptographically secure**. Use `SystemRandomNumberGenerator` for secrets.

Which one? `Xoshiro256PlusPlus` or `Xoshiro256StarStar` for general use; the 128-bit variants when state size matters; `Xoshiro256Plus` / `Xoroshiro128Plus` only for floating-point generation.

## Documentation

Full DocC documentation: <https://bare-swift.github.io/swift-random/>

## Source

Translated from the Rust crates [`rand_xoshiro`](https://crates.io/crates/rand_xoshiro) and [`rand_core`](https://crates.io/crates/rand_core) (seeding and byte-filling rules). See [NOTICE](NOTICE).

## License

Apache License 2.0 with LLVM exceptions. See [LICENSE](LICENSE).
