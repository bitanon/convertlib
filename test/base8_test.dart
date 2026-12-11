// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'package:convertlib/convertlib.dart';
import 'package:test/test.dart';

import 'utils.dart';

// Expected values: the bits of the input regrouped by 3, each group an octal
// digit; for one or two bytes that is `toRadixString(8)` of the number
// (0xFF is 377, 0xFFFF is 177777).

/// [bytes, octal] pairs that hold both ways.
const _vectors = [
  (<int>[], ''),
  ([1], '001'),
  ([0, 1], '000001'),
  ([1, 0], '000400'),
  ([0], '000'),
  ([0xFF], '377'),
  ([0xFF, 0xFF], '177777'),
  ([7], '007'),
  ([10], '012'),
  ([0, 10], '000012'),
  ([1, 2, 3, 4, 5, 6, 7, 8], '0004020060200501403410'),
];

void main() {
  group('Base-8 encoding known answers', () {
    for (final (input, output) in _vectors) {
      test('$input -> "$output"', () {
        expect(toOctal(input), output);
      });
    }
  });

  group('Base-8 decoding known answers', () {
    for (final (output, input) in _vectors) {
      test('"$input" -> $output', () {
        expect(fromOctal(input), output);
      });
    }

    test('a partial group decodes to its low bits', () {
      expect(fromOctal('12'), [10]);
    });

    // The fromOctal dartdoc examples.
    test('"400" -> [1, 0]', () {
      expect(fromOctal('400'), [1, 0]);
    });

    test('"4020060200501403410" -> [1, 2, 3, 4, 5, 6, 7, 8]', () {
      expect(fromOctal('4020060200501403410'), [1, 2, 3, 4, 5, 6, 7, 8]);
    });

    test('"200000" -> [1, 0, 0]', () {
      expect(fromOctal('200000'), [1, 0, 0]);
    });
  });

  group('Base-8 round trip', () {
    test('random bytes of every length to 99', () {
      for (int i = 0; i < 100; ++i) {
        var b = randomBytes(i);
        expect(fromOctal(toOctal(b)), b, reason: 'length $i');
      }
    });
  });

  group('Base-8 paths agree', () {
    test('input types agree: toOctal(b)', () {
      expectInputTypesAgree((b) => toOctal(b));
    });
  });

  group('Base-8 rejection', () {
    for (final (input, message) in const [
      ('182', 'Invalid character 56 at 1'),
      ('-10', 'Invalid character 45 at 0'),
      ('01a1', 'Invalid character 97 at 2'),
    ]) {
      test('"$input" throws "$message"', () {
        expect(() => fromOctal(input),
            throwsWith<FormatException>('FormatException: $message'));
      });
    }

    // Regression: the decoder masked each code unit with 0xFF, so U+0137
    // (low byte 0x37, '7') decoded as the digit 7.
    test('U+0137 and U+0130 are not octal digits', () {
      expect(
          () => fromOctal('ķ'),
          throwsWith<FormatException>(
              'FormatException: Invalid character 311 at 0'));
      expect(
          () => fromOctal('0000000İ'),
          throwsWith<FormatException>(
              'FormatException: Invalid character 304 at 7'));
      expect(tryFromOctal('ķ'), isNull);
    });
  });
}
