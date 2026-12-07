// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

// The seeded inputs of the differential tests in this folder. A fixed seed
// keeps failures reproducible; the preflight fuzz gate reruns the folder
// with other seeds and more rounds by rewriting the two constants below
// (see .claude/preflight-notes.md). Keep their spelling.

import 'dart:math';
import 'dart:typed_data';

const int seed = 1;
const int rounds = 500;

/// A generator seeded with [seed], one per test file.
Random seeded() => Random(seed);

/// [n] bytes from [rng].
Uint8List rndBytes(Random rng, int n) =>
    Uint8List.fromList(List.generate(n, (_) => rng.nextInt(256)));

/// [n] valid code points from [rng] across the full range, surrogates
/// excluded.
List<int> rndCodePoints(Random rng, int n) => List.generate(n, (_) {
      for (;;) {
        var c = rng.nextInt(0x110000);
        if (c < 0xD800 || c > 0xDFFF) return c;
      }
    });

/// Lowercase hex of [b], written out with `toRadixString`.
String hexRef(List<int> b) =>
    b.map((x) => x.toRadixString(16).padLeft(2, '0')).join();

/// The big-endian number of [bytes].
BigInt numberOf(List<int> bytes) {
  var v = BigInt.zero;
  for (final b in bytes) {
    v = (v << 8) | BigInt.from(b);
  }
  return v;
}

/// The digits of [b] as a big-endian number in [alphabet], after one
/// `alphabet[0]` per leading zero byte: the Base-36/58/62 rule.
String radixRef(List<int> b, String alphabet) {
  int z = 0;
  while (z < b.length && b[z] == 0) {
    z++;
  }
  var v = numberOf(b);
  final r = BigInt.from(alphabet.length);
  final digits = <String>[];
  for (; v > BigInt.zero; v ~/= r) {
    digits.add(alphabet[(v % r).toInt()]);
  }
  return alphabet[0] * z + digits.reversed.join();
}
