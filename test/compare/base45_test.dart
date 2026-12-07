// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

// Base-45 against outside references: other packages, dart:convert and
// dart:core, or the spec's own algorithm written out.

import 'dart:typed_data';

import 'package:convertlib/convertlib.dart';
import 'package:test/test.dart';

import '../utils.dart';
import 'fuzz.dart';

const _alphabet = r'0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ $%*+-./:';

// RFC 9285, section 4: [a, b] is n = a * 256 + b = c + d * 45 + e * 45^2,
// written as c d e; a single byte n = c + d * 45 as c d.
String _refEncode(List<int> b) {
  final s = StringBuffer();
  int i;
  for (i = 0; i + 1 < b.length; i += 2) {
    final n = b[i] * 256 + b[i + 1];
    s.write(_alphabet[n % 45]);
    s.write(_alphabet[n ~/ 45 % 45]);
    s.write(_alphabet[n ~/ 2025]);
  }
  if (i < b.length) {
    s.write(_alphabet[b[i] % 45]);
    s.write(_alphabet[b[i] ~/ 45]);
  }
  return s.toString();
}

// The bytes of a group of 2 or 3 characters, or null if it is not valid.
List<int>? _refDecodeGroup(String g) {
  int n = 0, m = 1;
  for (final ch in g.split('')) {
    final d = _alphabet.indexOf(ch);
    if (d < 0) return null;
    n += d * m;
    m *= 45;
  }
  if (g.length == 3) return n > 65535 ? null : [n ~/ 256, n % 256];
  return n > 255 ? null : [n];
}

// Decodes [s] passed to the decoder as a `Uint8List`, or returns null.
List<int>? _tryDecodeBytes(String s) {
  try {
    return Base45Codec.standard.decoder
        .convert(Uint8List.fromList(s.codeUnits));
  } on FormatException {
    return null;
  }
}

void main() {
  group('Base-45 vs references, random inputs (seed=$seed)', () {
    final rng = seeded();

    // RFC 9285, section 4: no package implements Base-45, so the formula
    // itself, with `%` and `~/` over the alphabet string.
    test('base45 vs the RFC 9285 formula', () {
      const a = r'0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ $%*+-./:';
      for (int i = 0; i < rounds; ++i) {
        var b = rndBytes(rng, rng.nextInt(65));
        var want = StringBuffer();
        int k;
        for (k = 0; k + 1 < b.length; k += 2) {
          final n = b[k] * 256 + b[k + 1];
          want.write('${a[n % 45]}${a[n ~/ 45 % 45]}${a[n ~/ 2025]}');
        }
        if (k < b.length) want.write('${a[b[k] % 45]}${a[b[k] ~/ 45]}');
        expect(toBase45(b), want.toString(), reason: 'round=$i input=$b');
        expect(fromBase45(want.toString()), b, reason: 'round=$i');
      }
    });
  });

  group('Base-45 vs references, fixed inputs', () {
    test('every 1- and 2-byte group vs the RFC 9285 formula', () {
      for (int a = 0; a < 256; a++) {
        final one = [a];
        expect(toBase45(one), _refEncode(one), reason: '$one');
        for (int b = 0; b < 256; b++) {
          final two = [a, b];
          final want = _refEncode(two);
          expect(toBase45(two), want, reason: '$two');
          expect(toBase45(Uint8List.fromList(two)), want, reason: '$two');
          expect(fromBase45(want), two, reason: want);
        }
      }
    });
    test('every 2- and 3-character string vs the RFC 9285 formula', () {
      int valid = 0;
      for (final x in _alphabet.split('')) {
        for (final y in _alphabet.split('')) {
          var g = '$x$y';
          var want = _refDecodeGroup(g);
          expect(tryFromBase45(g), want, reason: g);
          if (want != null) valid++;
          for (final z in _alphabet.split('')) {
            g = '$x$y$z';
            want = _refDecodeGroup(g);
            expect(tryFromBase45(g), want, reason: g);
            expect(_tryDecodeBytes(g), want, reason: g);
            if (want != null) valid++;
          }
        }
      }
      expect(valid, 256 + 65536);
    });
    test('random input vs the RFC 9285 formula', () {
      for (int i = 0; i < 200; i++) {
        final b = randomBytes(i % 70);
        final want = _refEncode(b);
        expect(toBase45(b), want, reason: '$b');
        expect(toBase45(b.toList()), want, reason: '$b');
        expect(fromBase45(want), b);
        expect(_tryDecodeBytes(want), b);
      }
    });
  });
}
