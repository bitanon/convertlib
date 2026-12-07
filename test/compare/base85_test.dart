// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

// Base-85 against outside references: other packages, dart:convert and
// dart:core, or the spec's own algorithm written out.

import 'package:base_codecs/base_codecs.dart' as bc;
import 'package:convertlib/convertlib.dart';
import 'package:test/test.dart';

import '../utils.dart';
import 'fuzz.dart';
import 'package:base_codecs/base_codecs.dart' as base_codecs;

String _unframe(String s) => s.substring(2, s.length - 2);

void main() {
  group('Base-85 vs references, random inputs (seed=$seed)', () {
    final rng = seeded();

    test('base85 z85 and ipv6 vs base_codecs', () {
      for (int i = 0; i < rounds; ++i) {
        var b = rndBytes(rng, rng.nextInt(17) * 4);
        var want = bc.base85ZEncode(b);
        expect(toBase85(b, codec: Base85Codec.z85), want,
            reason: 'round=$i input=$b');
        expect(fromBase85(want, codec: Base85Codec.z85), b, reason: 'round=$i');
        b = rndBytes(rng, 16);
        want = bc.base85IPv6Encode(b);
        expect(toBase85(b, codec: Base85Codec.ipv6), want,
            reason: 'round=$i input=$b');
        expect(fromBase85(want, codec: Base85Codec.ipv6), b,
            reason: 'round=$i');
      }
    });
  });

  group('Base-85 vs references, fixed inputs', () {
    // base_codecs 1.0.1 drops a final partial group that ends in a zero
    // byte (`[0]` even throws a RangeError), so such inputs end in 1 here,
    // and Python's answers for them are pinned in the encoding group.
    test('standard vs base_codecs Ascii85', () {
      for (int i = 0; i < 200; i++) {
        final b = randomBytes(i % 70);
        if (i % 3 == 0) b.fillRange(0, (i % 70) ~/ 2, 0);
        if (b.length % 4 != 0 && b.last == 0) b[b.length - 1] = 1;
        final want = _unframe(base_codecs.base85AsciiEncode(b));
        expect(toBase85(b), want, reason: '$b');
        expect(fromBase85(want), b);
        expect(fromBase85(base_codecs.base85AsciiEncode(b)), b);
      }
    });
    test('z85 vs base_codecs', () {
      for (int i = 0; i < 200; i++) {
        final b = randomBytes(i % 18 * 4);
        final want = base_codecs.base85ZEncode(b);
        expect(toBase85(b, codec: Base85Codec.z85), want, reason: '$b');
        expect(fromBase85(want, codec: Base85Codec.z85), b);
      }
    });
    test('ipv6 vs base_codecs', () {
      for (int i = 0; i < 200; i++) {
        final b = randomBytes(16);
        if (i % 5 == 0) b.fillRange(0, i % 16, 0);
        final want = base_codecs.base85IPv6Encode(b);
        expect(toBase85(b, codec: Base85Codec.ipv6), want, reason: '$b');
        expect(fromBase85(want, codec: Base85Codec.ipv6), b);
      }
    });
  });
}
