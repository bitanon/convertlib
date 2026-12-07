// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

// ISO-8859-1 and ASCII against dart:convert's `latin1` and `ascii`.

import 'dart:convert' as cvt;
import 'dart:math';

import 'package:convertlib/convertlib.dart';
import 'package:test/test.dart';

import 'fuzz.dart';

/// The result of [f], or 'rejected' if it throws.
Object? outcome(Object? Function() f) {
  try {
    return f();
  } on FormatException {
    return 'rejected';
  } on ArgumentError {
    return 'rejected';
  }
}

/// [n] random values in `-1..0x1FF`, mostly below [max], so most inputs are
/// valid and some are not.
List<int> values(Random rng, int n, int max) => List.generate(
    n,
    (_) =>
        rng.nextInt(20) == 0 ? rng.nextInt(0x201) - 1 : rng.nextInt(max + 1));

void main() {
  for (final (name, max, ref, refLenient, to, from, fromLenient) in [
    (
      'ISO-8859-1',
      0xFF,
      cvt.latin1,
      const cvt.Latin1Codec(allowInvalid: true),
      toLatin1,
      fromLatin1,
      (List<int> b) => fromLatin1(b, allowMalformed: true),
    ),
    (
      'ASCII',
      0x7F,
      cvt.ascii,
      const cvt.AsciiCodec(allowInvalid: true),
      toAscii,
      fromAscii,
      (List<int> b) => fromAscii(b, allowMalformed: true),
    ),
  ]) {
    group('$name vs dart:convert, random inputs (seed=$seed)', () {
      final rng = seeded();

      test('encode', () {
        for (int i = 0; i < rounds; ++i) {
          final codes = values(rng, rng.nextInt(40), max).where((c) => c >= 0);
          final text = String.fromCharCodes(codes);
          expect(outcome(() => to(text)), outcome(() => ref.encode(text)),
              reason: 'round=$i codes=$codes');
        }
      });

      test('decode, strict and lenient', () {
        for (int i = 0; i < rounds; ++i) {
          final bytes = values(rng, rng.nextInt(40), max);
          expect(outcome(() => from(bytes)), outcome(() => ref.decode(bytes)),
              reason: 'round=$i bytes=$bytes');
          expect(fromLenient(bytes), refLenient.decode(bytes),
              reason: 'round=$i bytes=$bytes');
        }
      });
    });
  }
}
