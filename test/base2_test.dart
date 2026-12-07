// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'package:convertlib/convertlib.dart';
import 'package:test/test.dart';

import 'utils.dart';

// Expected values: each byte written out with `toRadixString(2)`, 8 digits.

/// The 8-digit binary of each byte, from `toRadixString(2)`.
String _bits(List<int> b) =>
    b.map((x) => x.toRadixString(2).padLeft(8, '0')).join();

Matcher _fails(String message) => throwsA(
    isA<FormatException>().having((e) => e.message, 'message', message));

void main() {
  group('Base-2 encoding known answers', () {
    for (final (input, output) in const [
      (<int>[], ''),
      ([1], '00000001'),
      ([0], '00000000'),
      ([0x80], '10000000'),
      ([0xFF], '11111111'),
      ([0xFF, 0x00], '1111111100000000'),
      ([7], '00000111'),
      ([10], '00001010'),
      ([0, 10], '0000000000001010'),
    ]) {
      test('$input -> "$output"', () {
        expect(toBinary(input), output);
      });
    }

    test('random bytes match toRadixString(2)', () {
      for (int i = 0; i < 100; ++i) {
        var b = randomBytes(i);
        expect(toBinary(b), _bits(b), reason: 'length $i');
      }
    });
  });

  group('Base-2 decoding known answers', () {
    for (final (input, output) in const [
      ('', <int>[]),
      ('1010', [10]),
      ('00000000', [0]),
      ('10000000', [0x80]),
      ('11111111', [0xFF]),
      ('1111111100000000', [0xFF, 0x00]),
      ('01010', [10]),
      ('0001010', [10]),
      ('00001010', [10]),
      ('000001010', [0, 10]),
      ('0000000001010', [0, 10]),
      ('100001010', [1, 10]),
      ('10000001010', [4, 10]),
    ]) {
      test('"$input" -> $output', () {
        expect(fromBinary(input), output);
      });
    }

    test('a partial group gets leading zeros (dartdoc example)', () {
      expect(fromBinary('111111111'), [1, 255]);
      expect(fromBinary('111111111'), fromBinary('0000000111111111'));
    });

    test('toRadixString(2) of random bytes decodes back', () {
      for (int i = 0; i < 100; ++i) {
        var b = randomBytes(i);
        expect(fromBinary(_bits(b)), b, reason: 'length $i');
      }
    });
  });

  group('Base-2 round trip', () {
    test('random bytes of every length to 99', () {
      for (int i = 0; i < 100; ++i) {
        var b = randomBytes(i);
        expect(fromBinary(toBinary(b)), b, reason: 'length $i');
      }
    });
  });

  group('Base-2 paths agree', () {
    test('input types agree: toBinary(b)', () {
      expectInputTypesAgree((b) => toBinary(b));
    });
  });

  group('Base-2 rejection', () {
    for (final (input, message) in const [
      ('0158', 'Invalid character 53 at 2'),
      ('-10', 'Invalid character 45 at 0'),
      ('01a1', 'Invalid character 97 at 2'),
    ]) {
      test('"$input" throws "$message"', () {
        expect(() => fromBinary(input), _fails(message));
      });
    }
  });
}
