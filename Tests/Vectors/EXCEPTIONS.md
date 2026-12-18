# Test-parity exceptions

Per [RFC-0002](https://github.com/bare-swift/bare-swift/blob/main/rfcs/0002-test-parity-policy.md), this file documents why some upstream test cases are not ported.

## Source: `rand_xoshiro` 0.6.0

Ported in `Tests/RandomTests/ReferenceTests.swift`, with all expected values:

- `splitmix64.rs`: `reference`, `next_u32`
- `xoshiro256starstar.rs`, `xoshiro256plusplus.rs`, `xoshiro256plus.rs`: `reference`
- `xoroshiro128starstar.rs`, `xoroshiro128plusplus.rs`, `xoroshiro128plus.rs`: `reference`

Not ported:

- `xoshiro128*`, `xoroshiro64*`, `xoshiro512*` reference tests: those generators are not in v0.1.
- `Seed512` tests: the 512-bit seed type is not needed without the 512-bit generators.

## Additional checks

Upstream has no vectors for `seed_from_u64`, `jump`, `long_jump` or `fill_bytes_via_next`. `BehaviourTests.swift` pins them with values from a line-by-line Python model of the upstream code. The model was first checked against the upstream reference vectors above.

## Source: `rand_core` 0.6.4 and `getrandom` 0.2.15

`rand_core` contributes the `SeedableRng` / `fill_bytes_via_next` rules, tested above. `getrandom` is not ported: Swift's `SystemRandomNumberGenerator` already provides OS entropy without Foundation, so `init()` uses it. RFC-0045 listed `getrandom` as a source; this is the reason it isn't translated.

## Refresh

- `rand_xoshiro`: 0.6.0, `rand_core`: 0.6.4 (crates.io), 2026-12-18
