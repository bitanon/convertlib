// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

// True only where integers are doubles: dart2js.
const bool _web = identical(0, 0.0);

/// Compares [a] and [b] without stopping at the first mismatching element.
///
/// Returns true only if both have the same length and every element is equal.
/// Elements are compared as whole integers on every platform, so `[256]` does
/// not equal `[0]`, and on the web `[0x100000005]` does not equal `[5]`.
///
/// Lengths are public. A length mismatch returns false immediately.
/// For equal lengths the loop reads every element of both lists and
/// accumulates the differences before returning a result.
///
/// For MACs and digests, decode both inputs to byte arrays first. Decoding,
/// custom list access and runtime optimizations can affect timing. Dart
/// provides no guarantee of constant execution time across platforms.
///
/// Parameters:
/// - [a] and [b] are the byte sequences to compare.
///
/// {@category Bytes and words}
bool constantTimeEquals(List<int> a, List<int> b) {
  int n = a.length;
  if (n != b.length) {
    return false;
  }
  int i, d, diff = 0;
  if (_web) {
    // coverage:ignore-start
    // `^` keeps only the low 32 bits of a JavaScript number, so add up the
    // squared differences instead. Two different integers differ by at least
    // 1, and a sum of squares that are never negative is 0 only if each one
    // is, or Infinity if it overflows.
    for (i = 0; i < n; i++) {
      d = a[i] - b[i];
      diff += d * d;
    }
    // coverage:ignore-end
  } else {
    for (i = 0; i < n; i++) {
      diff |= a[i] ^ b[i];
    }
  }
  return diff == 0;
}
