// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Copyright (c) 2026 The bare-swift Project Authors.

/// Errors thrown by this module.
public enum RandomError: Error, Equatable, Sendable {
    /// A seed passed to `init(seedBytes:)` had the wrong number of bytes.
    case invalidSeedLength(expected: Int, actual: Int)
}

extension RandomError: CustomStringConvertible {
    public var description: String {
        switch self {
        case .invalidSeedLength(let expected, let actual):
            return "seed must be \(expected) bytes, got \(actual)"
        }
    }
}
