// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:convertlib/convertlib.dart';
import 'package:test/test.dart';

import 'utils.dart';

/// Collects the output of a chunked conversion.
class _Collect implements Sink<Iterable<int>> {
  final out = <int>[];

  @override
  void add(Iterable<int> data) => out.addAll(data);

  @override
  void close() {}
}

void main() {
  const standard = ISO8859Codec.standard;
  const lenient = ISO8859Codec.lenient;

  /// Every valid code, `0..0xFF`.
  final all = List<int>.generate(256, (i) => i);

  group('ISO-8859-1 encoding known answers', () {
    test('known strings', () {
      expect(toLatin1(''), isEmpty);
      expect(toLatin1('Hello!'), [0x48, 0x65, 0x6C, 0x6C, 0x6F, 0x21]);
      expect(toLatin1('\x00\x7F'), [0x00, 0x7F]);
      expect(toLatin1('café ÿ'), [0x63, 0x61, 0x66, 0xE9, 0x20, 0xFF]);
    });

    test('every valid character is its own code', () {
      expect(toLatin1(String.fromCharCodes(all)), all);
      expect(standard.encoder.convert(all), all);
    });
  });

  group('ISO-8859-1 decoding known answers', () {
    test('known bytes', () {
      expect(fromLatin1([]), '');
      expect(fromLatin1([0x48, 0x65, 0x6C, 0x6C, 0x6F, 0x21]), 'Hello!');
      expect(fromLatin1([0x00, 0x7F]), '\x00\x7F');
      expect(fromLatin1([0x63, 0x61, 0x66, 0xE9, 0x20, 0xFF]), 'café ÿ');
    });

    test('every valid byte is its own character', () {
      expect(fromLatin1(all), String.fromCharCodes(all));
      expect(standard.decoder.convert(all), all);
    });

    test('decode is String.fromCharCodes of convert', () {
      for (final input in [
        all,
        [0x41, 0x100, 0x42],
        <int>[]
      ]) {
        expect(lenient.decoder.decode(input),
            String.fromCharCodes(lenient.decoder.convert(input)));
      }
    });

    test('convert returns a new list', () {
      final input = Uint8List.fromList([1, 2, 3]);
      final out = standard.decoder.convert(input);
      expect(out, input);
      expect(identical(out, input), isFalse);
    });
  });

  group('ISO-8859-1 alphabet matches the spec', () {
    test('the codes are `0..0xFF`', () {
      for (final code in all) {
        expect(toLatin1(String.fromCharCode(code)), [code]);
        expect(fromLatin1([code]), String.fromCharCode(code));
      }
    });
  });

  group('ISO-8859-1 round trip', () {
    test('random text of every length', () {
      for (int n = 0; n < 100; n++) {
        final codes = randomNumbers(n, stop: 0xFF);
        final text = String.fromCharCodes(codes);
        expect(fromLatin1(toLatin1(text)), text, reason: 'length $n');
        expect(standard.decoder.convert(standard.encoder.convert(codes)), codes,
            reason: 'length $n');
      }
    });
  });

  group('ISO-8859-1 paths agree', () {
    test('codec beats the flags', () {
      expect(fromLatin1([0x100], codec: lenient), '\uFFFD');
      expect(
          () => fromLatin1([0x100], allowMalformed: true, codec: standard),
          throwsWith<FormatException>(
              'FormatException: Invalid byte 256 at 0'));
      expect(tryFromLatin1([0x100], codec: lenient), '\uFFFD');
      expect(toLatin1('Hi', codec: lenient), [0x48, 0x69]);
    });

    test('every input type agrees', () {
      List<int> valid(int n) => randomNumbers(n, stop: 0xFF);
      expectInputTypesAgree(standard.decoder.convert, make: valid);
      expectInputTypesAgree(standard.decoder.decode, make: valid);
      expectInputTypesAgree(lenient.decoder.decode);
      expectInputTypesAgree((input) => tryFromLatin1(input) ?? 'rejected');
      expectInputTypesAgree(standard.encoder.convert, make: valid);
    });

    test('bit widths', () {
      expect(standard.encoder.source, 8);
      expect(standard.encoder.target, 8);
      expect(standard.decoder.source, 8);
      expect(standard.decoder.target, 8);
    });

    test('encode is convert of the code units', () {
      final text = String.fromCharCodes(all);
      expect(standard.encoder.encode(text),
          standard.encoder.convert(text.codeUnits));
    });

    test('a stream equals the whole', () {
      for (final codec in [standard, lenient]) {
        for (final input in [
          all,
          [0x41, 0x100, 0x42, -1]
        ]) {
          for (final converter in [codec.encoder, codec.decoder]) {
            Object whole, streamed;
            try {
              whole = converter.convert(input).toList();
            } on FormatException {
              whole = FormatException;
            }
            try {
              final collect = _Collect();
              final sink = converter.startChunkedConversion(collect);
              for (int i = 0; i < input.length; i += 3) {
                sink.add(input.sublist(
                    i, i + 3 > input.length ? input.length : i + 3));
              }
              sink.close();
              streamed = collect.out;
            } on FormatException {
              streamed = FormatException;
            }
            expect(streamed, whole);
          }
        }
      }
    });
  });

  group('ISO-8859-1 rejection', () {
    test('a character above U+00FF does not encode', () {
      expect(
          () => toLatin1('ab\u0100'),
          throwsWith<FormatException>(
              'FormatException: Invalid character 256 at 2'));
      expect(
          () => standard.encoder.convert([-1]),
          throwsWith<FormatException>(
              'FormatException: Invalid character -1 at 0'));
      expect(
          () => standard.encoder.convert([0x100]),
          throwsWith<FormatException>(
              'FormatException: Invalid character 256 at 0'));
    });

    // Text is checked after it is copied, 8 characters a step; the first
    // invalid character is reported wherever it is.
    test('the first character above U+00FF is reported', () {
      for (int n = 1; n <= 20; n++) {
        for (int p = 0; p < n; p++) {
          final codes = List<int>.filled(n, 0x41)..[p] = 0x100;
          if (p + 1 < n) codes[n - 1] = 0x101;
          expect(
              () => toLatin1(String.fromCharCodes(codes)),
              throwsWith<FormatException>(
                  'FormatException: Invalid character 256 at $p'),
              reason: 'length $n');
        }
      }
    });

    test('a byte outside `0..0xFF` does not decode', () {
      for (final bad in [0x100, 0x100, -1]) {
        expect(
            () => fromLatin1([0x41, bad]),
            throwsWith<FormatException>(
                'FormatException: Invalid byte $bad at 1'));
        expect(tryFromLatin1([0x41, bad]), isNull);
        expect(fromLatin1([0x41, bad], allowMalformed: true), 'A\uFFFD');
      }
    });
  });
}
