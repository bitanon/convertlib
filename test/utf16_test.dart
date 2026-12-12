// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:convertlib/convertlib.dart';
import 'package:test/test.dart';

import 'fixtures/utf16_vectors.dart';

import 'utils.dart';

List<int> _hex(String hex) => [
      for (int i = 0; i < hex.length; i += 2)
        int.parse(hex.substring(i, i + 2), radix: 16)
    ];

List<int> _codes(String? csv) =>
    csv == null || csv.isEmpty ? [] : csv.split(',').map(int.parse).toList();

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
  const bom = UTF16Codec.standard;
  const be = UTF16Codec.bigEndian;
  const le = UTF16Codec.littleEndian;
  const lenientBe = UTF16Codec(allowMalformed: true);
  const lenientLe = UTF16Codec(littleEndian: true, allowMalformed: true);

  group('UTF-16 encoding known answers', () {
    test('matches Python', () {
      for (final v in utf16EncodeVectors) {
        final text = String.fromCharCodes(_codes(v.$1));
        expect(toUtf16(text), _hex(v.$2), reason: v.$1);
        expect(toUtf16(text, littleEndian: true), _hex(v.$3), reason: v.$1);
        expect(toUtf16(text, codec: bom), _hex(v.$4), reason: v.$1);
        expect(be.encoder.convert(_codes(v.$1)), _hex(v.$2), reason: v.$1);
        expect(
            UTF16Codec.littleEndian.encoder.convert(_codes(v.$1)), _hex(v.$3),
            reason: v.$1);
        expect(bom.encoder.convert(_codes(v.$1)), _hex(v.$4), reason: v.$1);
      }
    });

    test('code points U+1F600, A, U+10FFFF (RFC 2781, section 2.1)', () {
      // U+1F600 = D83D DE00 and U+10FFFF = DBFF DFFF
      const codes = [0x1F600, 0x41, 0x10FFFF];
      expect(be.encoder.convert(codes), _hex('d83dde000041dbffdfff'));
      expect(UTF16Codec.littleEndian.encoder.convert(codes),
          _hex('3dd800de4100ffdbffdf'));
      expect(bom.encoder.convert(codes), _hex('feffd83dde000041dbffdfff'));
    });

    test('a byte order mark alone for an empty input', () {
      expect(toUtf16('', codec: bom), reference('\uFEFF'));
      expect(toUtf16('', littleEndian: true, bom: true),
          reference('\uFEFF', le: true));
      expect(toUtf16(''), isEmpty);
    });

    test('a surrogate pair is one code point', () {
      expect(
          be.encoder.convert([0xD83D, 0xDE00]), be.encoder.convert([0x1F600]));
    });
  });

  group('UTF-16 decoding known answers', () {
    test('matches Python, strict and lenient', () {
      for (final v in utf16DecodeVectors) {
        final input = _hex(v.$1);
        Object? strict(UTF16Codec c) {
          try {
            return c.decoder.convert(input);
          } on FormatException {
            return null;
          }
        }

        final reason = v.$1;
        expect(strict(be), v.$2 == null ? isNull : _codes(v.$2),
            reason: reason);
        expect(lenientBe.decoder.convert(input), _codes(v.$3), reason: reason);
        expect(strict(le), v.$4 == null ? isNull : _codes(v.$4),
            reason: reason);
        expect(lenientLe.decoder.convert(input), _codes(v.$5), reason: reason);
      }
    });

    test('decode is String.fromCharCodes of convert', () {
      Object? run(Object Function() f) {
        try {
          return f();
        } on FormatException {
          return FormatException;
        }
      }

      for (final v in utf16DecodeVectors) {
        final input = _hex(v.$1);
        for (final codec in <UTF16Codec>[
          be,
          le,
          bom,
          lenientBe,
          lenientLe,
          const UTF16Codec(bom: true, allowMalformed: true),
        ]) {
          expect(
            run(() => codec.decoder.decode(input)),
            run(() => String.fromCharCodes(codec.decoder.convert(input))),
            reason: v.$1,
          );
        }
      }
    });

    test('standard reads the byte order mark and removes it', () {
      expect(fromUtf16(reference('\uFEFFhi'), codec: bom), 'hi');
      expect(fromUtf16(reference('\uFEFFhi', le: true), codec: bom), 'hi');
      // without a mark, big-endian (RFC 2781, section 4.3)
      expect(fromUtf16(reference('hi'), codec: bom), 'hi');
      // only the first mark is one
      expect(fromUtf16(reference('\uFEFF\uFEFF'), codec: bom), '\uFEFF');
    });

    test('a byte order mark falls back to the default when absent', () {
      const leBom = UTF16Codec(littleEndian: true, bom: true);
      expect(fromUtf16(reference('hi', le: true), codec: leBom), 'hi');
      expect(fromUtf16(reference('\uFEFFhi'), codec: leBom), 'hi');
    });

    test('bigEndian and littleEndian keep a leading U+FEFF', () {
      expect(fromUtf16(reference('\uFEFFa')), '\uFEFFa');
      expect(fromUtf16(reference('\uFEFFa', le: true), littleEndian: true),
          '\uFEFFa');
    });

    test('lenient clips values outside 0..255', () {
      final input = reference('A').map((x) => x | 0x100).toList();
      expect(fromUtf16(input, allowMalformed: true), 'A');
    });
  });

  group('UTF-16 round trip', () {
    final codecs = {
      'standard': bom,
      'bigEndian': be,
      'littleEndian': le,
      'littleEndian with BOM': const UTF16Codec(littleEndian: true, bom: true),
      'lenient': lenientLe,
    };
    codecs.forEach((name, codec) {
      test(name, () {
        for (int n = 0; n < 100; n++) {
          final points = randomCodePoints(n);
          final bytes = codec.encoder.convert(points);
          expect(codec.decoder.convert(bytes), points, reason: 'length $n');
          final text = String.fromCharCodes(points);
          expect(fromUtf16(toUtf16(text, codec: codec), codec: codec), text);
        }
      });
    });
  });

  group('UTF-16 paths agree', () {
    test('codec: beats littleEndian and bom', () {
      expect(toUtf16('A', littleEndian: true, bom: true, codec: be),
          reference('A'));
      expect(
          fromUtf16(reference('A', le: true), littleEndian: false, codec: le),
          'A');
    });

    test('codec: beats allowMalformed', () {
      final odd = [...reference('A'), 0];
      expect(tryFromUtf16(odd, allowMalformed: true, codec: be), isNull);
      expect(fromUtf16(odd, codec: lenientBe), 'A\uFFFD');
    });

    test('flags choose the codec', () {
      expect(toUtf16('A', littleEndian: true), reference('A', le: true));
      expect(toUtf16('A', bom: true), reference('\uFEFFA'));
      expect(toUtf16('A', littleEndian: true, bom: true),
          reference('\uFEFFA', le: true));
      expect(fromUtf16(reference('A', le: true), littleEndian: true), 'A');
      expect(fromUtf16(reference('\uFEFFA', le: true), bom: true), 'A');
      expect(
          fromUtf16([...reference('A'), 0], allowMalformed: true), 'A\uFFFD');
    });

    test('bit widths: code points in, octets out', () {
      expect(be.encoder.source, 32);
      expect(be.encoder.target, 8);
      expect(be.decoder.source, 8);
      expect(be.decoder.target, 32);
    });

    test('identical codecs are the same constant', () {
      expect(identical(const UTF16Codec(), be), isTrue);
      expect(identical(const UTF16Codec(bom: true), bom), isTrue);
      expect(identical(lenientBe.encoder, be.encoder), isTrue);
      expect(lenientLe.decoder.allowMalformed, isTrue);
      expect(lenientLe.decoder.littleEndian, isTrue);
      expect(bom.encoder.bom, isTrue);
    });

    test('input types agree: fromUtf16(b, allowMalformed: true)', () {
      expectInputTypesAgree((b) => fromUtf16(b, allowMalformed: true));
    });
  });

  group('UTF-16 rejection', () {
    test('a length that is not a multiple of the code unit', () {
      for (int extra = 1; extra < 16 ~/ 8; extra++) {
        final input = [...reference('A'), ...List.filled(extra, 0x41)];
        expect(
            () => fromUtf16(input),
            throwsWith<FormatException>(
                'FormatException: Invalid length: odd number of bytes'));
        expect(tryFromUtf16(input), isNull);
      }
    });

    test('a value outside 0..255', () {
      for (final x in [-1, 0x100]) {
        final input = reference('AB')..[1] = x;
        expect(
            () => fromUtf16(input),
            throwsWith<FormatException>(
                'FormatException: Invalid byte $x at 1'));
        expect(
            () => be.decoder.convert([...input, ...reference('C')]),
            throwsWith<FormatException>(
                'FormatException: Invalid byte $x at 1'));
      }
    });

    // On the web, `|` and `&` keep only the low 32 bits of a number, and
    // these values decoded as the byte 2^32 below or above them.
    test('a value 2^32 away from a byte', () {
      for (final x in [0x100000041, -0xFFFFFFBF]) {
        final input = reference('AB')..[1] = x;
        expect(
            () => fromUtf16(input),
            throwsWith<FormatException>(
                'FormatException: Invalid byte $x at 1'));
        expect(tryFromUtf16(input), isNull);
      }
      expect(
          () => be.decoder.convert([0xD8, 0, 0x1000000DC, 0]),
          throwsWith<FormatException>(
              'FormatException: Invalid byte 4294967516 at 2'));
      // Not a byte order mark, so the bytes are read from the start.
      expect(
          () => fromUtf16([0x1000000FE, 0xFF, 0, 0x41], bom: true),
          throwsWith<FormatException>(
              'FormatException: Invalid byte 4294967550 at 0'));
    });

    test('a value outside 0..255 in the low surrogate of a pair', () {
      // The low 8 bits make a valid pair, so only the range check fails.
      expect(
          () => be.decoder.convert([0xD8, 0, 0x1DC, 0]),
          throwsWith<FormatException>(
              'FormatException: Invalid byte 476 at 2'));
      expect(
          () => be.decoder.convert([0xD8, 0, 0xDC, 0x100]),
          throwsWith<FormatException>(
              'FormatException: Invalid byte 256 at 3'));
      expect(lenientBe.decoder.convert([0xD8, 0, 0x1DC, 0]), [0x10000]);
    });

    // A byte list and a plain list take different decoding loops.
    test('unpaired surrogates', () {
      final high = 16 == 16 ? [0xD8, 0x00] : [0, 0, 0xD8, 0];
      final low = 16 == 16 ? [0xDC, 0x00] : [0, 0, 0xDC, 0];
      for (final bytes in [false, true]) {
        List<int> of(List<int> x) => bytes ? Uint8List.fromList(x) : x;
        expect(
            () => fromUtf16(of(high)),
            throwsWith<FormatException>(
                'FormatException: Unpaired high surrogate 55296 at 0'),
            reason: 'bytes=$bytes');
        expect(
            () => fromUtf16(of(low)),
            throwsWith<FormatException>(
                'FormatException: Unpaired low surrogate 56320 at 0'),
            reason: 'bytes=$bytes');
        expect(
            () => fromUtf16(of([...high, ...reference('A')])),
            throwsWith<FormatException>(
                'FormatException: Unpaired high surrogate 55296 at 0'),
            reason: 'bytes=$bytes');
        expect(fromUtf16(of(high), allowMalformed: true), '\uFFFD',
            reason: 'bytes=$bytes');
      }
    });

    test('the encoder rejects lone surrogates and values above U+10FFFF', () {
      for (final (bad, message) in [
        ([0xD800], 'Unpaired high surrogate 55296 at 0'),
        ([0xDC00], 'Unpaired low surrogate 56320 at 0'),
        ([0xD800, 0x41], 'Invalid surrogate pair (55296, 65) at 1'),
        ([0x110000], 'Invalid code 1114112 at 0'),
        ([-1], 'Invalid code -1 at 0'),
      ]) {
        expect(() => be.encoder.convert(bad),
            throwsWith<FormatException>('FormatException: $message'),
            reason: '$bad');
      }
      expect(
          () => toUtf16(String.fromCharCode(0xD800)),
          throwsWith<FormatException>(
              'FormatException: Unpaired high surrogate 55296 at 0'));
    });
  });
}
