import 'dart:typed_data';

import 'package:convertlib/convertlib.dart';
import 'package:test/test.dart';

import './utils.dart';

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
  group('Test base36', () {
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

    group('encoding <-> decoding', () {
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

    group('encoding', () {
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

    group('decoding', () {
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

    group('invalid input', () {
      for (final s in ['-1', 'ab c', 'a_b', '0.1', 'é']) {
        test('"$s"', () {
          expect(() => fromBase36(s), throwsFormatException);
          expect(tryFromBase36(s), isNull);
        });
      }
      test('error names the character and position', () {
        expect(
          () => fromBase36('abc!'),
          throwsA(isA<FormatException>().having(
              (e) => e.message, 'message', 'Invalid character 33 at 3')),
        );
      });
      test('valid input is not null', () {
        expect(tryFromBase36('13x8yd7ywi'), 'foobar'.codeUnits);
      });
    });

    group('differential', () {
      test('every byte value vs BigInt', () {
        for (int v = 1; v < 256; v++) {
          final b = Uint8List.fromList([v, 255 - v, v ^ 0x5a]);
          expect(toBase36(b), _number(b).toRadixString(36), reason: '$b');
          expect(fromBase36(_number(b).toRadixString(36)), b);
        }
      });
    });
  });
}
