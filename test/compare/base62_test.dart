// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

// Base-62 against outside references: other packages, dart:convert and
// dart:core, or the spec's own algorithm written out.

import 'dart:typed_data';

import 'package:base_x/base_x.dart' as bx;
import 'package:convertlib/convertlib.dart';
import 'package:test/test.dart';

import '../utils.dart';
import 'fuzz.dart';

const _standard =
    '0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz';
const _lowerFirst =
    '0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ';

String _reference(List<int> bytes, String alphabet) {
  int z = 0;
  while (z < bytes.length && bytes[z] == 0) {
    z++;
  }
  var v = BigInt.zero;
  for (final b in bytes) {
    v = (v << 8) | BigInt.from(b);
  }
  final r = BigInt.from(62);
  final digits = <String>[];
  for (; v > BigInt.zero; v ~/= r) {
    digits.add(alphabet[(v % r).toInt()]);
  }
  return '0' * z + digits.reversed.join();
}

void main() {
  group('Base-62 vs references, random inputs (seed=$seed)', () {
    final rng = seeded();

    test('base62 vs BigInt and base_x', () {
      const standard =
          '0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz';
      const lowerFirst =
          '0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ';
      for (int i = 0; i < rounds; ++i) {
        var b = rndBytes(rng, rng.nextInt(65));
        if (i.isEven) b.fillRange(0, rng.nextInt(b.length + 1), 0);
        var e1 = radixRef(b, standard), e2 = radixRef(b, lowerFirst);
        expect(toBase62(b), e1, reason: 'round=$i input=$b');
        expect(toBase62(b, lowerFirst: true), e2, reason: 'round=$i input=$b');
        expect(fromBase62(e1), b, reason: 'round=$i');
        expect(fromBase62(e2, lowerFirst: true), b, reason: 'round=$i');
        expect(e1, bx.BaseXCodec(standard).encode(b), reason: 'round=$i');
        expect(e2, bx.BaseXCodec(lowerFirst).encode(b), reason: 'round=$i');
      }
    });
  });

  group('Base-62 vs references, fixed inputs', () {
    test('both alphabets vs base_x', () {
      for (int i = 0; i < 100; ++i) {
        final b = randomBytes(i);
        if (i % 3 == 0) b.fillRange(0, i ~/ 3, 0);
        for (final c in [
          [Base62Codec.standard, _standard],
          [Base62Codec.lowerFirst, _lowerFirst],
        ]) {
          final codec = c[0] as Base62Codec;
          final ref = bx.BaseXCodec(c[1] as String);
          final want = ref.encode(b);
          expect(toBase62(b, codec: codec), want, reason: '$b');
          expect(fromBase62(want, codec: codec), ref.decode(want));
        }
      }
    });
    test('both alphabets vs BigInt', () {
      for (int i = 0; i < 100; ++i) {
        final b = randomBytes(i);
        if (i % 3 == 0) b.fillRange(0, i ~/ 3, 0);
        for (final c in [
          [Base62Codec.standard, _standard],
          [Base62Codec.lowerFirst, _lowerFirst],
        ]) {
          final codec = c[0] as Base62Codec;
          final want = _reference(b, c[1] as String);
          expect(toBase62(b, codec: codec), want, reason: '$b');
          expect(fromBase62(want, codec: codec), Uint8List.fromList(b));
        }
      }
    });
  });
}
