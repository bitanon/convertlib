// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

// Base-36 against outside references: other packages, dart:convert and
// dart:core, or the spec's own algorithm written out.

import 'dart:typed_data';

import 'package:convertlib/convertlib.dart';
import 'package:test/test.dart';

import 'fuzz.dart';

BigInt _number(List<int> bytes) {
  var v = BigInt.zero;
  for (final b in bytes) {
    v = (v << 8) | BigInt.from(b);
  }
  return v;
}

void main() {
  group('Base-36 vs references, random inputs (seed=$seed)', () {
    final rng = seeded();

    test('base36 vs BigInt.toRadixString(36)', () {
      for (int i = 0; i < rounds; ++i) {
        var b = rndBytes(rng, rng.nextInt(65));
        if (i.isEven) b.fillRange(0, rng.nextInt(b.length + 1), 0);
        int z = 0;
        while (z < b.length && b[z] == 0) {
          z++;
        }
        var v = BigInt.zero;
        for (final x in b) {
          v = (v << 8) | BigInt.from(x);
        }
        var expected = '0' * z + (z == b.length ? '' : v.toRadixString(36));
        expect(toBase36(b), expected, reason: 'round=$i input=$b');
        expect(toBase36(b, upper: true), expected.toUpperCase(),
            reason: 'round=$i input=$b');
        expect(fromBase36(expected), b, reason: 'round=$i');
        expect(fromBase36(expected.toUpperCase()), b, reason: 'round=$i');
      }
    });
  });

  group('Base-36 vs references, fixed inputs', () {
    test('every byte value vs BigInt', () {
      for (int v = 1; v < 256; v++) {
        final b = Uint8List.fromList([v, 255 - v, v ^ 0x5a]);
        expect(toBase36(b), _number(b).toRadixString(36), reason: '$b');
        expect(fromBase36(_number(b).toRadixString(36)), b);
      }
    });
  });
}
