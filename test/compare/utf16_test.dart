// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

// UTF-16 against outside references: other packages, dart:convert and
// dart:core, or the spec's own algorithm written out.

import 'package:charset/charset.dart' as cs;
import 'package:convertlib/convertlib.dart';
import 'package:test/test.dart';

import '../utils.dart';
import 'fuzz.dart';
import 'dart:math';

/// The octets of [text], built from `String.codeUnits` (UTF-16) or
/// `String.runes` (UTF-32), independent of the codec.
List<int> reference(String text, {bool le = false}) {
  const size = 16 ~/ 8;
  final units = size == 2 ? text.codeUnits : text.runes.toList();
  return [
    for (final u in units)
      for (int k = 0; k < size; k++) (u >> (8 * (le ? k : size - 1 - k))) & 0xFF
  ];
}

void main() {
  group('UTF-16 vs references, random inputs (seed=$seed)', () {
    final rng = seeded();

    test('utf16 and utf32 vs String.codeUnits and String.runes', () {
      List<int> octets(Iterable<int> units, int size, bool le) => [
            for (final u in units)
              for (int k = 0; k < size; k++)
                (u >> (8 * (le ? k : size - 1 - k))) & 0xFF
          ];
      for (int i = 0; i < rounds; ++i) {
        final s = String.fromCharCodes(rndCodePoints(rng, rng.nextInt(30)));
        for (final le in [false, true]) {
          final u16 = octets(s.codeUnits, 2, le);
          final u32 = octets(s.runes, 4, le);
          expect(toUtf16(s, littleEndian: le), u16, reason: 'round=$i $s');
          expect(toUtf32(s, littleEndian: le), u32, reason: 'round=$i $s');
          expect(fromUtf16(u16, littleEndian: le), s, reason: 'round=$i');
          expect(fromUtf32(u32, littleEndian: le), s, reason: 'round=$i');
        }
      }
    });
  });

  group('UTF-16 vs references, fixed inputs', () {
    test('encoding matches String.codeUnits / String.runes', () {
      final random = Random();
      for (int n = 0; n < 200; n++) {
        final text = String.fromCharCodes(randomCodePoints(random.nextInt(40)));
        expect(toUtf16(text), reference(text));
        expect(toUtf16(text, littleEndian: true), reference(text, le: true));
        expect(fromUtf16(reference(text)), text);
        expect(fromUtf16(reference(text, le: true), littleEndian: true), text);
      }
    });
  });

  // package:charset drops the code unit after an unpaired high surrogate,
  // where the WHATWG Encoding Standard keeps it, so only well-formed input is
  // decoded. Its encoder writes U+FFFD for each half of a surrogate pair, so
  // only text without one is encoded. A byte list and a plain list take
  // different decoding loops.
  group('UTF-16 vs charset, random inputs (seed=$seed)', () {
    final rng = seeded();
    const encoder = cs.Utf16Encoder();
    const decoder = cs.Utf16Decoder();

    // [n] random code points below U+10000, surrogates excluded.
    String bmp(int n) => String.fromCharCodes(List.generate(n, (_) {
          for (;;) {
            final c = rng.nextInt(0x10000);
            if (c < 0xD800 || c > 0xDFFF) return c;
          }
        }));

    test('encoding text without surrogate pairs', () {
      for (int i = 0; i < rounds; ++i) {
        final s = bmp(rng.nextInt(40));
        expect(toUtf16(s), encoder.encodeUtf16Be(s), reason: 'round=$i');
        expect(toUtf16(s, littleEndian: true), encoder.encodeUtf16Le(s),
            reason: 'round=$i');
        expect(toUtf16(s, bom: true), encoder.encodeUtf16Be(s, true),
            reason: 'round=$i');
        expect(toUtf16(s, bom: true, littleEndian: true),
            encoder.encodeUtf16Le(s, true),
            reason: 'round=$i');
      }
    });

    test('decoding, both byte orders, without a byte order mark', () {
      for (int i = 0; i < rounds; ++i) {
        final s = String.fromCharCodes(rndCodePoints(rng, rng.nextInt(40)));
        final be = toUtf16(s);
        final le = toUtf16(s, littleEndian: true);
        final fromBe = decoder.decodeUtf16Be(be, 0, null, false);
        final fromLe = decoder.decodeUtf16Le(le, 0, null, false);
        for (final List<int> input in [be, be.toList()]) {
          expect(fromUtf16(input), fromBe, reason: 'round=$i');
          expect(UTF16Codec.bigEndian.decoder.convert(input), fromBe.runes,
              reason: 'round=$i');
        }
        for (final List<int> input in [le, le.toList()]) {
          expect(fromUtf16(input, littleEndian: true), fromLe,
              reason: 'round=$i');
          expect(UTF16Codec.littleEndian.decoder.convert(input), fromLe.runes,
              reason: 'round=$i');
        }
      }
    });

    test('decoding with a byte order mark', () {
      for (int i = 0; i < rounds; ++i) {
        final s = String.fromCharCodes(rndCodePoints(rng, rng.nextInt(40)));
        final be = toUtf16(s, bom: true);
        final le = toUtf16(s, bom: true, littleEndian: true);
        for (final List<int> input in [be, be.toList(), le, le.toList()]) {
          expect(fromUtf16(input, bom: true), cs.utf16.decode(input),
              reason: 'round=$i');
        }
      }
    });
  });
}
