// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

// True only where integers are doubles: dart2js.
const bool _web = identical(0, 0.0);

/// Compares [a] and [b] for equality in constant time.
///
/// Returns true only if both have the same length and every element is equal.
/// Elements are compared as whole integers on every platform, so `[256]` does
/// not equal `[0]`, and on the web `[0x100000005]` does not equal `[5]`.
/// The comparison does not exit early on the first mismatching element, so its
/// running time depends only on the length of the inputs and not on where they
/// differ. This makes it safe for comparing secrets such as MACs and message
/// digests, where an early return would leak how many leading bytes matched.
///
/// The length of the inputs is not treated as secret: a length mismatch returns
/// false immediately. This is the only early return, and it branches only on
/// the public lengths — never on the contents. Once the lengths match, every
/// element is folded into an accumulator with no data-dependent branch, so the
/// running time depends only on the length.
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
