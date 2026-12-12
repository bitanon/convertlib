// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:convertlib/convertlib.dart';
import 'package:test/test.dart';

import 'utils.dart';

// Expected values: the RFC 4648 section 10 vectors (shown there in
// uppercase), and bytes written out with `toRadixString(16)`. The
// differential tests against other packages are in compare/base16_test.dart.

/// 19 bytes and their hex, from `toRadixString(16)`.
const _buffer = [
  244, 11, 21, 63, 222, 56, 63, 111, 57, 64, 22, 56, 32, //
  55, 115, 178, 138, 230, 251
];
const _bufferLower = 'f40b153fde383f6f39401638203773b28ae6fb';
const _bufferUpper = 'F40B153FDE383F6F39401638203773B28AE6FB';

void main() {
  group('Base-16 encoding known answers', () {
    // RFC 4648 section 10: [input, lower, upper].
    for (final v in const [
      ['', '', ''],
      ['f', '66', '66'],
      ['fo', '666f', '666F'],
      ['foo', '666f6f', '666F6F'],
      ['foob', '666f6f62', '666F6F62'],
      ['fooba', '666f6f6261', '666F6F6261'],
      ['foobar', '666f6f626172', '666F6F626172'],
    ]) {
      test('RFC 4648 "${v[0]}" -> "${v[1]}" and "${v[2]}"', () {
        expect(toHex(v[0].codeUnits), v[1]);
        expect(toHex(v[0].codeUnits, upper: true), v[2]);
      });
    }

    for (final (input, output) in const [
      (<int>[], ''),
      ([5], '05'),
      ([12], '0c'),
      ([16], '10'),
      ([0, 0, 0], '000000'),
    ]) {
      test('$input -> "$output"', () {
        expect(toHex(input), output);
      });
    }

    test('19 bytes, lower and upper case', () {
      expect(toHex(_buffer), _bufferLower);
      expect(toHex(_buffer, upper: true), _bufferUpper);
    });
  });

  group('Base-16 decoding known answers', () {
    for (final v in const [
      ['', ''],
      ['f', '66'],
      ['fo', '666f'],
      ['foo', '666f6f'],
      ['foob', '666f6f62'],
      ['fooba', '666f6f6261'],
      ['foobar', '666f6f626172'],
    ]) {
      test('RFC 4648 "${v[1]}" and its uppercase -> "${v[0]}"', () {
        expect(fromHex(v[1]), v[0].codeUnits);
        expect(fromHex(v[1].toUpperCase()), v[0].codeUnits);
      });
    }

    for (final (input, output) in const [
      ('', <int>[]),
      ('5', [5]),
      ('c', [12]),
      ('0c', [12]),
      ('00c', [0, 12]),
      ('000c', [0, 12]),
      ('0000c', [0, 0, 12]),
      ('000000', [0, 0, 0]),
    ]) {
      test('"$input" -> $output', () {
        expect(fromHex(input), output);
      });
    }

    test('odd length decodes as if a 0 were prepended (dartdoc example)', () {
      expect(fromHex('abc'), [0x0a, 0xbc]);
      expect(fromHex('abc'), fromHex('0abc'));
    });

    test('19 bytes, lower and upper case', () {
      expect(fromHex(_bufferLower), _buffer);
      expect(fromHex(_bufferUpper), _buffer);
    });
  });

  group('Base-16 round trip', () {
    for (final upper in [false, true]) {
      test(upper ? 'upper case' : 'lower case', () {
        for (int i = 0; i < 100; ++i) {
          var b = randomBytes(i);
          expect(fromHex(toHex(b, upper: upper)), b, reason: 'length $i');
        }
      });
    }
  });

  group('Base-16 paths agree', () {
    test('parameter overrides: codec: beats upper', () {
      expect(toHex([12]), '0c');
      expect(toHex([12], codec: Base16Codec.upper), '0C');
      expect(toHex([12], codec: Base16Codec.lower, upper: true), '0c');
    });

    test('input types agree: toHex(b)', () {
      expectInputTypesAgree((b) => toHex(b));
      expectInputTypesAgree((b) => toHex(b, upper: true));
    });

    // The decoder has three loops: a `String` read through `codeUnitAt`
    // (`fromHex`), a `Uint8List`, and any other `List<int>`. They must agree
    // on the output and on which character an error reports: the last
    // invalid one, since decoding scans right to left.
    final decoder = Base16Codec.lower.decoder;
    for (final MapEntry(key: input, value: expected) in {
      '': <int>[],
      'f40b153FDE383F6F': [244, 11, 21, 63, 222, 56, 63, 111],
      'abc': [0x0a, 0xbc],
    }.entries) {
      test('decoder input types agree on "$input"', () {
        expect(fromHex(input), expected);
        expect(decoder.convert(Uint8List.fromList(input.codeUnits)), expected);
        expect(decoder.convert(List<int>.of(input.codeUnits)), expected);
      });
    }

    for (final MapEntry(key: input, value: message) in {
      'abcd:f': 'Invalid character 58 at 4',
      'g0': 'Invalid character 103 at 0',
      '0g': 'Invalid character 103 at 1',
      '??': 'Invalid character 63 at 1',
      'q1': 'Invalid character 113 at 0', // last table entry
      'r1': 'Invalid character 114 at 0', // just past the table
      'zz': 'Invalid character 122 at 1',
      'xab': 'Invalid character 120 at 0', // odd leading digit
      'ÿ0': 'Invalid character 255 at 0',
    }.entries) {
      test('decoder input types agree: "$input" throws "$message"', () {
        expect(() => fromHex(input),
            throwsWith<FormatException>('FormatException: $message'));
        expect(() => decoder.convert(Uint8List.fromList(input.codeUnits)),
            throwsWith<FormatException>('FormatException: $message'));
        expect(() => decoder.convert(List<int>.of(input.codeUnits)),
            throwsWith<FormatException>('FormatException: $message'));
      });
    }
  });

  group('Base-16 rejection', () {
    for (final (input, message) in const [
      (':;<=>?', 'Invalid character 63 at 5'),
      ('Error', 'Invalid character 114 at 4'),
      ('-10', 'Invalid character 45 at 0'),
      ('something', 'Invalid character 103 at 8'),
    ]) {
      test('"$input" throws "$message"', () {
        expect(() => fromHex(input),
            throwsWith<FormatException>('FormatException: $message'));
        expect(tryFromHex(input), isNull);
      });
    }

    // Regression: the decoder masked each code unit with 0xFF, so U+0130 and
    // U+0131 (low bytes '0' and '1') decoded as [0x01].
    test('U+0130 U+0131 and U+0141 are not hex digits', () {
      expect(
          () => fromHex('İı'),
          throwsWith<FormatException>(
              'FormatException: Invalid character 305 at 1'));
      expect(
          () => fromHex('0Ł'),
          throwsWith<FormatException>(
              'FormatException: Invalid character 321 at 1'));
      expect(tryFromHex('İı'), isNull);
    });

    // On the web, `|` keeps only the low 32 bits of a number, and these
    // values decoded as the digit 2^32 below or above them.
    test('a value 2^32 away from a digit', () {
      for (final (codec, x) in [
        (Base16Codec.upper, 0x100000041), // A
        (Base16Codec.lower, 0x100000066), // f
        (Base16Codec.upper, -0xFFFFFFBF), // A
      ]) {
        expect(
            () => codec.decoder.convert([x, 0x30]),
            throwsWith<FormatException>(
                'FormatException: Invalid character $x at 0'),
            reason: '$x');
      }
    });

    test('code units above 0xFF name their value', () {
      expect(
          () => fromHex('İ0'),
          throwsWith<FormatException>(
              'FormatException: Invalid character 304 at 0'));
      expect(
          () => Base16Codec.lower.decoder.convert([0x30, 0x141]),
          throwsWith<FormatException>(
              'FormatException: Invalid character 321 at 1'));
    });

    test('negative values name their value', () {
      expect(
          () => Base16Codec.lower.decoder.convert([-1, 0x30]),
          throwsWith<FormatException>(
              'FormatException: Invalid character -1 at 0'));
    });
  });
}
