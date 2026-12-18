# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/).

## [Unreleased]

## [0.1.0] - 2026-12-18

### Added
- `SeedableGenerator`, a `RandomNumberGenerator` refinement with `init(seed: UInt64)`, `init(seedBytes:)`, entropy-seeded `init()`, `next32()`, `fill(_:)` and `bytes(count:)`, following rand_core's `SeedableRng` and `fill_bytes_via_next`.
- Generators: `SplitMix64`, `Xoshiro256PlusPlus`, `Xoshiro256StarStar`, `Xoshiro256Plus`, `Xoroshiro128PlusPlus`, `Xoroshiro128StarStar` and `Xoroshiro128Plus`, each with `jump()` and `longJump()` (except SplitMix64).
- `RandomError`, the single error enum.
- Tests port every rand_xoshiro reference vector for these generators, plus seeding, jump and byte-fill checks.

### Limitations
- The 32-bit generators (`Xoshiro128*`, `Xoroshiro64*`) and the 512-bit ones (`Xoshiro512*`) are not ported yet.
- No OS entropy syscall wrapper: `init()` uses the standard library's `SystemRandomNumberGenerator`, which already wraps `getrandom` / `arc4random_buf`.
