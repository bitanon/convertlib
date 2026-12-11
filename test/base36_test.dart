// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'package:convertlib/convertlib.dart';
import 'package:test/test.dart';

import 'utils.dart';

// Expected values: computed with Python's arbitrary-precision integers
// (int.from_bytes, then repeated divmod by 36), with one '0' per leading zero
// byte; and BigInt.toRadixString(36), which uses the same digits.

BigInt _number(List<int> bytes) {
  var v = BigInt.zero;
  for (final b in bytes) {
    v = (v << 8) | BigInt.from(b);
  }
  return v;
}

void main() {
  group('Base-36 encoding known answers', () {
    for (final c in [
      ['', ''],
      ['f', '2u'],
      ['fo', 'k8f'],
      ['foo', '3zvxr'],
      ['foob', 'sf742q'],
      ['fooba', '5m42kzfl'],
      ['foobar', '13x8yd7ywi'],
      ['Hello World!', '2678lx5gvmsv1dro9b5'],
    ]) {
      test('"${c[0]}" -> ${c[1]}', () {
        expect(toBase36(c[0].codeUnits), c[1]);
        expect(toBase36(c[0].codeUnits, upper: true), c[1].toUpperCase());
      });
    }
    test('zero bytes are leading 0s', () {
      expect(toBase36([0, 0, 255]), '0073');
      expect(toBase36([0]), '0');
      expect(toBase36([0, 0, 0]), '000');
    });
    test('uses only the low 8 bits of each element', () {
      expect(toBase36([0x166, 0x16f]), toBase36('fo'.codeUnits));
    });
    test('matches BigInt.toRadixString(36)', () {
      for (int i = 1; i < 100; ++i) {
        final b = randomBytes(i)..[0] |= 1; // no leading zero byte
        expect(toBase36(b), _number(b).toRadixString(36), reason: '$b');
      }
    });
  });

  group('Base-36 decoding known answers', () {
    test('13x8yd7ywi -> foobar', () {
      expect(fromBase36('13x8yd7ywi'), 'foobar'.codeUnits);
    });
    test('accepts uppercase and mixed case', () {
      expect(fromBase36('13X8YD7YWI'), 'foobar'.codeUnits);
      expect(fromBase36('13x8Yd7yWi'), 'foobar'.codeUnits);
      expect(fromBase36('2678LX5GVMSV1DRO9B5'), 'Hello World!'.codeUnits);
    });
    test('leading 0s are zero bytes', () {
      expect(fromBase36('0073'), [0, 0, 255]);
      expect(fromBase36('000'), [0, 0, 0]);
    });
    test('"" -> []', () {
      expect(fromBase36(''), isEmpty);
    });
  });

  group('Base-36 alphabet matches the spec', () {
    // A single byte below the radix encodes to the one digit of that value.
    // Expected strings: Wikipedia "Base36" and "Base62".
    String alphaOf(RadixEncoder e, int radix) =>
        String.fromCharCodes(List.generate(radix, (v) => e.convert([v])[0]));

    test('base36 lowercase', () {
      expect(alphaOf(Base36Codec.standard.encoder, 36),
          '0123456789abcdefghijklmnopqrstuvwxyz');
    });
    test('base36 uppercase', () {
      expect(alphaOf(Base36Codec.upper.encoder, 36),
          '0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ');
    });
  });

  group('Base-36 round trip', () {
    for (final e in {
      'standard': Base36Codec.standard,
      'upper': Base36Codec.upper,
    }.entries) {
      test(e.key, () {
        for (int i = 0; i < 100; ++i) {
          final b = randomBytes(i);
          // Some leading zeros, which encode as '0'.
          if (i % 5 == 0 && i > 0) b.fillRange(0, i ~/ 5, 0);
          final r = toBase36(b, codec: e.value);
          expect(fromBase36(r, codec: e.value), equals(b), reason: '$b');
        }
      });
    }
  });

  group('Base-36 paths agree', () {
    test('parameter overrides', () {
      final s = 'foobar'.codeUnits;
      expect(toBase36(s), '13x8yd7ywi');
      expect(toBase36(s, upper: true), '13X8YD7YWI');
      expect(toBase36(s, codec: Base36Codec.upper), '13X8YD7YWI');
      expect(
          toBase36(s, upper: true, codec: Base36Codec.standard), '13x8yd7ywi');
      expect(toBase36Bytes(s, upper: true), '13X8YD7YWI'.codeUnits);
      expect(toBase36Bytes(s, codec: Base36Codec.standard),
          '13x8yd7ywi'.codeUnits);
      expect(fromBase36('13X8YD7YWI', codec: Base36Codec.upper), s);
    });

    test('input types agree: toBase36(b)', () {
      expectInputTypesAgree((b) => toBase36(b));
    });
    test('input types agree: toBase36Bytes(b)', () {
      expectInputTypesAgree((b) => toBase36Bytes(b));
    });
  });

  group('Base-36 rejection', () {
    for (final (s, message) in [
      ('-1', 'FormatException: Invalid character 45 at 0'),
      ('ab c', 'FormatException: Invalid character 32 at 2'),
      ('a_b', 'FormatException: Invalid character 95 at 1'),
      ('0.1', 'FormatException: Invalid character 46 at 1'),
      ('é', 'FormatException: Invalid character 233 at 0'),
    ]) {
      test('"$s"', () {
        expect(() => fromBase36(s), throwsWith<FormatException>(message));
        expect(tryFromBase36(s), isNull);
      });
    }
    test('error names the character and position', () {
      expect(
        () => fromBase36('abc!'),
        throwsWith<FormatException>(
            'FormatException: Invalid character 33 at 3'),
      );
    });
    test('valid input is not null', () {
      expect(tryFromBase36('13x8yd7ywi'), 'foobar'.codeUnits);
    });
  });
}
