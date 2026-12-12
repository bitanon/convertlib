// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

// UTF-32 against outside references: other packages, dart:convert and
// dart:core, or the spec's own algorithm written out.

import 'dart:typed_data';

import 'package:charset/charset.dart' as cs;
import 'package:convertlib/convertlib.dart';
import 'package:test/test.dart';

import '../utils.dart';
import 'fuzz.dart';
import 'dart:math';

/// The octets of [text], built from `String.codeUnits` (UTF-16) or
/// `String.runes` (UTF-32), independent of the codec.
List<int> reference(String text, {bool le = false}) {
  const size = 32 ~/ 8;
  final units = size == 2 ? text.codeUnits : text.runes.toList();
  return [
    for (final u in units)
      for (int k = 0; k < size; k++) (u >> (8 * (le ? k : size - 1 - k))) & 0xFF
  ];
}

void main() {
  group('UTF-32 vs references, fixed inputs', () {
    test('encoding matches String.codeUnits / String.runes', () {
      final random = Random();
      for (int n = 0; n < 200; n++) {
        final text = String.fromCharCodes(randomCodePoints(random.nextInt(40)));
        expect(toUtf32(text), reference(text));
        expect(toUtf32(text, littleEndian: true), reference(text, le: true));
        expect(fromUtf32(reference(text)), text);
        expect(fromUtf32(reference(text, le: true), littleEndian: true), text);
      }
    });
  });

  // A byte list and a plain list take different decoding loops. charset
  // decodes U+10FFFF as U+FFFD (it checks `codepoint < 0x10FFFF`), so valid
  // input must decode back to the string that was encoded, and charset is
  // the reference for encoding and for malformed input.
  group('UTF-32 vs charset, random inputs (seed=$seed)', () {
    final rng = seeded();
    const encoder = cs.Utf32Encoder();
    const decoder = cs.Utf32Decoder();

    test('both byte orders, without a byte order mark', () {
      for (int i = 0; i < rounds; ++i) {
        final s = String.fromCharCodes(rndCodePoints(rng, rng.nextInt(40)));
        final be = encoder.encodeUtf32Be(s);
        final le = encoder.encodeUtf32Le(s);
        expect(toUtf32(s), be, reason: 'round=$i');
        expect(toUtf32(s, littleEndian: true), le, reason: 'round=$i');
        for (final List<int> input in [be, be.toList()]) {
          expect(fromUtf32(input), s, reason: 'round=$i');
          expect(UTF32Codec.bigEndian.decoder.convert(input), s.runes,
              reason: 'round=$i');
        }
        for (final List<int> input in [Uint8List.fromList(le), le]) {
          expect(fromUtf32(input, littleEndian: true), s, reason: 'round=$i');
          expect(UTF32Codec.littleEndian.decoder.convert(input), s.runes,
              reason: 'round=$i');
        }
      }
    });

    test('with a byte order mark', () {
      for (int i = 0; i < rounds; ++i) {
        final s = String.fromCharCodes(rndCodePoints(rng, rng.nextInt(40)));
        final be = encoder.encodeUtf32Be(s, true);
        expect(toUtf32(s, bom: true), be, reason: 'round=$i');
        for (final List<int> input in [be, be.toList()]) {
          expect(fromUtf32(input, bom: true), s, reason: 'round=$i');
        }
      }
    });

    // Surrogates, code points above U+10FFFF and a length that is not a
    // multiple of 4 each decode to U+FFFD in both.
    test('malformed input, allowMalformed', () {
      for (int i = 0; i < rounds; ++i) {
        final b = Uint8List.fromList(List.generate(rng.nextInt(33), (_) {
          final c = rng.nextInt(6);
          return c == 0
              ? 0xD8 + rng.nextInt(8)
              : c == 1
                  ? 0
                  : c == 2
                      ? 0x10
                      : rng.nextInt(256);
        }));
        final be = decoder.decodeUtf32Be(b, 0, null, false);
        final le = decoder.decodeUtf32Le(b, 0, null, false);
        for (final List<int> input in [b, b.toList()]) {
          expect(fromUtf32(input, allowMalformed: true), be,
              reason: 'round=$i input=$b');
          expect(fromUtf32(input, allowMalformed: true, littleEndian: true), le,
              reason: 'round=$i input=$b');
        }
      }
    });
  });
}
