// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'package:convertlib/convertlib.dart';
import 'package:test/test.dart';

import 'utils.dart';

// Expected values: computed with Python's arbitrary-precision integers
// (int.from_bytes, then repeated divmod by 62 into each alphabet), with one
// '0' per leading zero byte; BigInt digits of the same number; and the
// `base_x` package, a port of the JavaScript base-x library.

void main() {
  group('Base-62 encoding known answers', () {
    for (final c in [
      ['', '', ''],
      ['f', '1e', '1E'],
      ['fo', '6ox', '6OX'],
      ['foo', 'SAPP', 'sapp'],
      ['foob', '1sIyuo', '1SiYUO'],
      ['fooba', '7kENWa1', '7KenwA1'],
      ['foobar', 'VytN8Wjy', 'vYTn8wJY'],
      ['Hello World!', 'T8dgcjRGkZ3aysdN', 't8DGCJrgKz3AYSDn'],
    ]) {
      test('"${c[0]}" -> ${c[1]}', () {
        expect(toBase62(c[0].codeUnits), c[1]);
        expect(toBase62(c[0].codeUnits, lowerFirst: true), c[2]);
      });
    }
    test('zero bytes are leading 0s', () {
      expect(toBase62([0, 0, 255]), '0047');
      expect(toBase62([0, 0, 255], lowerFirst: true), '0047');
      expect(toBase62([0, 0, 0]), '000');
    });
    test('uses only the low 8 bits of each element', () {
      expect(toBase62([0x166, 0x16f]), toBase62('fo'.codeUnits));
    });
  });

  group('Base-62 decoding known answers', () {
    test('VytN8Wjy -> foobar', () {
      expect(fromBase62('VytN8Wjy'), 'foobar'.codeUnits);
      expect(fromBase62('vYTn8wJY', lowerFirst: true), 'foobar'.codeUnits);
    });
    test('is case-sensitive', () {
      expect(fromBase62('vYTn8wJY'), isNot('foobar'.codeUnits));
    });
    test('leading 0s are zero bytes', () {
      expect(fromBase62('0047'), [0, 0, 255]);
      expect(fromBase62('000'), [0, 0, 0]);
    });
    test('"" -> []', () {
      expect(fromBase62(''), isEmpty);
    });
  });

  group('Base-62 alphabet matches the spec', () {
    // A single byte below the radix encodes to the one digit of that value.
    // Expected strings: Wikipedia "Base36" and "Base62".
    String alphaOf(RadixEncoder e, int radix) =>
        String.fromCharCodes(List.generate(radix, (v) => e.convert([v])[0]));
    test('base62 standard', () {
      expect(alphaOf(Base62Codec.standard.encoder, 62),
          '0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz');
    });
    test('base62 lower-first', () {
      expect(alphaOf(Base62Codec.lowerFirst.encoder, 62),
          '0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ');
    });
  });

  group('Base-62 round trip', () {
    for (final e in {
      'standard': Base62Codec.standard,
      'lowerFirst': Base62Codec.lowerFirst,
    }.entries) {
      test(e.key, () {
        for (int i = 0; i < 100; ++i) {
          final b = randomBytes(i);
          // Some leading zeros, which encode as '0'.
          if (i % 5 == 0 && i > 0) b.fillRange(0, i ~/ 5, 0);
          final r = toBase62(b, codec: e.value);
          expect(fromBase62(r, codec: e.value), equals(b), reason: '$b');
        }
      });
    }
  });

  group('Base-62 paths agree', () {
    test('parameter overrides', () {
      final s = 'foobar'.codeUnits;
      expect(toBase62(s), 'VytN8Wjy');
      expect(toBase62(s, lowerFirst: true), 'vYTn8wJY');
      expect(toBase62(s, codec: Base62Codec.lowerFirst), 'vYTn8wJY');
      expect(toBase62(s, lowerFirst: true, codec: Base62Codec.standard),
          'VytN8Wjy');
      expect(toBase62Bytes(s, lowerFirst: true), 'vYTn8wJY'.codeUnits);
      expect(fromBase62('vYTn8wJY', lowerFirst: true), s);
      expect(
          fromBase62('VytN8Wjy', lowerFirst: true, codec: Base62Codec.standard),
          s);
      expect(tryFromBase62('vYTn8wJY', lowerFirst: true), s);
    });

    test('input types agree: toBase62(b)', () {
      expectInputTypesAgree((b) => toBase62(b));
    });
  });

  group('Base-62 rejection', () {
    for (final (s, message) in [
      ('-1', 'FormatException: Invalid character 45 at 0'),
      ('ab c', 'FormatException: Invalid character 32 at 2'),
      ('a_b', 'FormatException: Invalid character 95 at 1'),
      ('a+b', 'FormatException: Invalid character 43 at 1'),
      ('é', 'FormatException: Invalid character 233 at 0'),
    ]) {
      test('"$s"', () {
        expect(() => fromBase62(s), throwsWith<FormatException>(message));
        expect(() => fromBase62(s, lowerFirst: true),
            throwsWith<FormatException>(message));
        expect(tryFromBase62(s), isNull);
      });
    }
    test('error names the character and position', () {
      expect(
        () => fromBase62('abc='),
        throwsWith<FormatException>(
            'FormatException: Invalid character 61 at 3'),
      );
    });
  });
}
