import 'dart:typed_data';

import 'package:base_x/base_x.dart' as bx;
import 'package:convertlib/convertlib.dart';
import 'package:test/test.dart';

import './utils.dart';

// Expected values: computed with Python's arbitrary-precision integers
// (int.from_bytes, then repeated divmod by 62 into each alphabet), with one
// '0' per leading zero byte; BigInt digits of the same number; and the
// `base_x` package, a port of the JavaScript base-x library.

const _standard =
    '0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz';
const _lowerFirst =
    '0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ';

String _reference(List<int> bytes, String alphabet) {
  int z = 0;
  while (z < bytes.length && bytes[z] == 0) {
    z++;
  }
  var v = BigInt.zero;
  for (final b in bytes) {
    v = (v << 8) | BigInt.from(b);
  }
  final r = BigInt.from(62);
  final digits = <String>[];
  for (; v > BigInt.zero; v ~/= r) {
    digits.add(alphabet[(v % r).toInt()]);
  }
  return '0' * z + digits.reversed.join();
}

void main() {
  group('Test base62', () {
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

    group('encoding <-> decoding', () {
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

    group('encoding', () {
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

    group('decoding', () {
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

    group('invalid input', () {
      for (final s in ['-1', 'ab c', 'a_b', 'a+b', 'é']) {
        test('"$s"', () {
          expect(() => fromBase62(s), throwsFormatException);
          expect(() => fromBase62(s, lowerFirst: true), throwsFormatException);
          expect(tryFromBase62(s), isNull);
        });
      }
      test('error names the character and position', () {
        expect(
          () => fromBase62('abc='),
          throwsA(isA<FormatException>().having(
              (e) => e.message, 'message', 'Invalid character 61 at 3')),
        );
      });
    });

    group('differential', () {
      test('both alphabets vs base_x', () {
        for (int i = 0; i < 100; ++i) {
          final b = randomBytes(i);
          if (i % 3 == 0) b.fillRange(0, i ~/ 3, 0);
          for (final c in [
            [Base62Codec.standard, _standard],
            [Base62Codec.lowerFirst, _lowerFirst],
          ]) {
            final codec = c[0] as Base62Codec;
            final ref = bx.BaseXCodec(c[1] as String);
            final want = ref.encode(b);
            expect(toBase62(b, codec: codec), want, reason: '$b');
            expect(fromBase62(want, codec: codec), ref.decode(want));
          }
        }
      });
      test('both alphabets vs BigInt', () {
        for (int i = 0; i < 100; ++i) {
          final b = randomBytes(i);
          if (i % 3 == 0) b.fillRange(0, i ~/ 3, 0);
          for (final c in [
            [Base62Codec.standard, _standard],
            [Base62Codec.lowerFirst, _lowerFirst],
          ]) {
            final codec = c[0] as Base62Codec;
            final want = _reference(b, c[1] as String);
            expect(toBase62(b, codec: codec), want, reason: '$b');
            expect(fromBase62(want, codec: codec), Uint8List.fromList(b));
          }
        }
      });
    });
  });
}
