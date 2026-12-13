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
  const standard = ASCIICodec.standard;
  const lenient = ASCIICodec.lenient;

  /// Every valid code, `0..0x7F`.
  final all = List<int>.generate(128, (i) => i);

  group('ASCII encoding known answers', () {
    test('known strings', () {
      expect(toAscii(''), isEmpty);
      expect(toAscii('Hello!'), [0x48, 0x65, 0x6C, 0x6C, 0x6F, 0x21]);
      expect(toAscii('\x00\x7F'), [0x00, 0x7F]);
    });

    test('every valid character is its own code', () {
      expect(toAscii(String.fromCharCodes(all)), all);
      expect(standard.encoder.convert(all), all);
    });
  });

  group('ASCII decoding known answers', () {
    test('known bytes', () {
      expect(fromAscii([]), '');
      expect(fromAscii([0x48, 0x65, 0x6C, 0x6C, 0x6F, 0x21]), 'Hello!');
      expect(fromAscii([0x00, 0x7F]), '\x00\x7F');
    });

    test('every valid byte is its own character', () {
      expect(fromAscii(all), String.fromCharCodes(all));
      expect(standard.decoder.convert(all), all);
    });

    test('decode is String.fromCharCodes of convert', () {
      for (final input in [
        all,
        [0x41, 0x80, 0x42],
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

  group('ASCII alphabet matches the spec', () {
    test('the codes are `0..0x7F`', () {
      for (final code in all) {
        expect(toAscii(String.fromCharCode(code)), [code]);
        expect(fromAscii([code]), String.fromCharCode(code));
      }
    });
  });

  group('ASCII round trip', () {
    test('random text of every length', () {
      for (int n = 0; n < 100; n++) {
        final codes = randomNumbers(n, stop: 0x7F);
        final text = String.fromCharCodes(codes);
        expect(fromAscii(toAscii(text)), text, reason: 'length $n');
        expect(standard.decoder.convert(standard.encoder.convert(codes)), codes,
            reason: 'length $n');
      }
    });
  });

  group('ASCII paths agree', () {
    test('codec beats the flags', () {
      expect(fromAscii([0x80], codec: lenient), '\uFFFD');
      expect(
          () => fromAscii([0x80], allowMalformed: true, codec: standard),
          throwsWith<FormatException>(
              'FormatException: Invalid byte 128 at 0'));
      expect(tryFromAscii([0x80], codec: lenient), '\uFFFD');
      expect(toAscii('Hi', codec: lenient), [0x48, 0x69]);
    });

    test('every input type agrees', () {
      List<int> valid(int n) => randomNumbers(n, stop: 0x7F);
      expectInputTypesAgree(standard.decoder.convert, make: valid);
      expectInputTypesAgree(standard.decoder.decode, make: valid);
      expectInputTypesAgree(lenient.decoder.decode);
      expectInputTypesAgree((input) => tryFromAscii(input) ?? 'rejected');
      expectInputTypesAgree(standard.encoder.convert, make: valid);
    });

    test('bit widths', () {
      expect(standard.encoder.source, 7);
      expect(standard.encoder.target, 8);
      expect(standard.decoder.source, 8);
      expect(standard.decoder.target, 7);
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
          [0x41, 0x80, 0x42, -1]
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

  group('ASCII rejection', () {
    test('a character above U+007F does not encode', () {
      expect(
          () => toAscii('ab\u0080'),
          throwsWith<FormatException>(
              'FormatException: Invalid character 128 at 2'));
      expect(
          () => standard.encoder.convert([-1]),
          throwsWith<FormatException>(
              'FormatException: Invalid character -1 at 0'));
      expect(
          () => standard.encoder.convert([0x80]),
          throwsWith<FormatException>(
              'FormatException: Invalid character 128 at 0'));
    });

    // Text is checked after it is copied, 8 characters a step; the first
    // invalid character is reported wherever it is.
    test('the first character above U+007F is reported', () {
      for (int n = 1; n <= 20; n++) {
        for (int p = 0; p < n; p++) {
          final codes = List<int>.filled(n, 0x41)..[p] = 0x80;
          if (p + 1 < n) codes[n - 1] = 0xFF;
          expect(
              () => toAscii(String.fromCharCodes(codes)),
              throwsWith<FormatException>(
                  'FormatException: Invalid character 128 at $p'),
              reason: 'length $n');
        }
      }
    });

    test('a byte outside `0..0x7F` does not decode', () {
      for (final bad in [0x80, 0x100, -1]) {
        expect(
            () => fromAscii([0x41, bad]),
            throwsWith<FormatException>(
                'FormatException: Invalid byte $bad at 1'));
        expect(tryFromAscii([0x41, bad]), isNull);
        expect(fromAscii([0x41, bad], allowMalformed: true), 'A\uFFFD');
      }
    });
  });
}
