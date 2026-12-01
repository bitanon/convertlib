import 'dart:typed_data';

import 'package:convertlib/convertlib.dart';
import 'package:test/test.dart';

import './utils.dart';

// Expected values: the examples of RFC 9285 (section 4.3), and its formula
// (section 4) in the `_ref*` functions below. No Dart package or Python
// standard module implements Base-45, so the differential group compares
// against that formula, written with `%` and `~/` over the alphabet string
// instead of the codec's tables and multiply-shifts, for every 1- and 2-byte
// group and every 2- and 3-character string.

const _alphabet = r'0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ $%*+-./:';

// RFC 9285, section 4: [a, b] is n = a * 256 + b = c + d * 45 + e * 45^2,
// written as c d e; a single byte n = c + d * 45 as c d.
String _refEncode(List<int> b) {
  final s = StringBuffer();
  int i;
  for (i = 0; i + 1 < b.length; i += 2) {
    final n = b[i] * 256 + b[i + 1];
    s.write(_alphabet[n % 45]);
    s.write(_alphabet[n ~/ 45 % 45]);
    s.write(_alphabet[n ~/ 2025]);
  }
  if (i < b.length) {
    s.write(_alphabet[b[i] % 45]);
    s.write(_alphabet[b[i] ~/ 45]);
  }
  return s.toString();
}

// The bytes of a group of 2 or 3 characters, or null if it is not valid.
List<int>? _refDecodeGroup(String g) {
  int n = 0, m = 1;
  for (final ch in g.split('')) {
    final d = _alphabet.indexOf(ch);
    if (d < 0) return null;
    n += d * m;
    m *= 45;
  }
  if (g.length == 3) return n > 65535 ? null : [n ~/ 256, n % 256];
  return n > 255 ? null : [n];
}

// Decodes [s] passed to the decoder as a `Uint8List`, or returns null.
List<int>? _tryDecodeBytes(String s) {
  try {
    return Base45Codec.standard.decoder
        .convert(Uint8List.fromList(s.codeUnits));
  } on FormatException {
    return null;
  }
}

void main() {
  group('Test base45', () {
    test('parameter overrides', () {
      final s = 'AB'.codeUnits;
      expect(toBase45(s), 'BB8');
      expect(toBase45(s, codec: Base45Codec.standard), 'BB8');
      expect(toBase45Bytes(s, codec: Base45Codec.standard), 'BB8'.codeUnits);
      expect(fromBase45('BB8', codec: Base45Codec.standard), s);
      expect(tryFromBase45('BB8', codec: Base45Codec.standard), s);
    });

    test('encoding <-> decoding', () {
      for (int i = 0; i < 100; ++i) {
        final b = randomBytes(i);
        final r = toBase45(b);
        expect(r.length, i ~/ 2 * 3 + i % 2 * 2);
        expect(fromBase45(r), equals(b), reason: '$b');
        expect(toBase45Bytes(b), r.codeUnits);
      }
    });

    group('encoding', () {
      // RFC 9285, section 4.3.
      for (final c in [
        ['AB', 'BB8'],
        ['Hello!!', '%69 VD92EX0'],
        ['base-45', 'UJCLQE7W581'],
        ['ietf!', 'QED8WEX0'],
        ['', ''],
        ['f', 'C2'],
        ['fo', 'X.C'],
        ['foo', 'X.CL2'],
        ['foob', 'X.CT3E'],
        ['fooba', 'X.CT3E72'],
        ['foobar', 'X.CT3EGEC'],
      ]) {
        test('"${c[0]}" -> "${c[1]}"', () {
          expect(toBase45(c[0].codeUnits), c[1]);
        });
      }
      test('the smallest and largest groups', () {
        expect(toBase45([0]), '00');
        expect(toBase45([255]), 'U5');
        expect(toBase45([0, 0]), '000');
        expect(toBase45([255, 255]), 'FGW');
        expect(toBase45([0x80, 0x00]), _refEncode([0x80, 0x00]));
        expect(toBase45([0x01, 0x00]), _refEncode([0x01, 0x00]));
      });
      test('uses only the low 8 bits of each element', () {
        expect(toBase45([0x141, 0x142, 0x121]), toBase45('AB!'.codeUnits));
      });
    });

    group('decoding', () {
      // RFC 9285, section 4.3.
      for (final c in [
        ['BB8', 'AB'],
        ['%69 VD92EX0', 'Hello!!'],
        ['UJCLQE7W581', 'base-45'],
        ['QED8WEX0', 'ietf!'],
        ['', ''],
        ['X.CT3EGEC', 'foobar'],
      ]) {
        test('"${c[0]}" -> "${c[1]}"', () {
          expect(fromBase45(c[0]), c[1].codeUnits);
        });
      }
      test('the largest groups', () {
        expect(fromBase45('FGW'), [255, 255]);
        expect(fromBase45('U5'), [255]);
      });
    });

    group('invalid input', () {
      void rejects(List<int> s, String message) {
        expect(
          () => Base45Codec.standard.decoder.convert(s),
          throwsA(isA<FormatException>()
              .having((e) => e.message, 'message', message)),
          reason: '$s',
        );
        if (s.every((x) => x >= 0 && x <= 0xFFFF)) {
          expect(tryFromBase45(String.fromCharCodes(s)), isNull);
        }
        // The decoder has a separate loop for `Uint8List` input.
        if (s.every((x) => x >= 0 && x <= 0xFF)) {
          expect(
            () => Base45Codec.standard.decoder.convert(Uint8List.fromList(s)),
            throwsA(isA<FormatException>()
                .having((e) => e.message, 'message', message)),
            reason: 'Uint8List $s',
          );
        }
      }

      test('characters outside the alphabet', () {
        // Lowercase is not in the alphabet: RFC 9285 has only uppercase.
        rejects('bb8'.codeUnits, 'Invalid character 98 at 0');
        rejects('BB8b'.codeUnits, 'Invalid length');
        rejects('BB8bB8'.codeUnits, 'Invalid character 98 at 3');
        rejects('B_8'.codeUnits, 'Invalid character 95 at 1');
        rejects('B#8'.codeUnits, 'Invalid character 35 at 1');
        // -1 + 1 * 45 = 44 is a valid value: only the digit test catches the
        // `#`, and on the web `|` is unsigned, so it must test the bit.
        rejects('#10'.codeUnits, 'Invalid character 35 at 0');
        rejects('#1'.codeUnits, 'Invalid character 35 at 0');
        rejects('BB8BB#'.codeUnits, 'Invalid character 35 at 5');
        rejects([0x30, 0xFF, 0x30], 'Invalid character 255 at 1');
        rejects(
            [0x30, 0x30, 0x30, 0x30, 0x30, 0x80], 'Invalid character 128 at 5');
        rejects('BB~'.codeUnits, 'Invalid character 126 at 2');
        rejects('BB8#2'.codeUnits, 'Invalid character 35 at 3');
        rejects('BB8C='.codeUnits, 'Invalid character 61 at 4');
        rejects('BB8ĀC2'.codeUnits, 'Invalid character 256 at 3');
      });
      test('codes outside 0 to 127', () {
        rejects([-1, 0x30, 0x30], 'Invalid character -1 at 0');
        rejects(
            [0x30, 0x30, 0x30, 0x30, 0x10030], 'Invalid character 65584 at 4');
        rejects([0x30, 0x100000030, 0x30], 'Invalid character 4294967344 at 1');
      });
      test('a group of 3 characters above 65535', () {
        // RFC 9285, section 6: GGW is 65536.
        rejects('GGW'.codeUnits, 'Invalid group at 0');
        rejects('BB8:::'.codeUnits, 'Invalid group at 3');
      });
      test('a final group of 2 characters above 255', () {
        rejects('V5'.codeUnits, 'Invalid group at 0');
        rejects('BB8::'.codeUnits, 'Invalid group at 3');
      });
      test('a final group of 1 character', () {
        rejects('B'.codeUnits, 'Invalid length');
        rejects('BB8B'.codeUnits, 'Invalid length');
      });
      test('valid input is not null', () {
        expect(tryFromBase45('BB8'), 'AB'.codeUnits);
      });
    });

    group('differential', () {
      test('every 1- and 2-byte group vs the RFC 9285 formula', () {
        for (int a = 0; a < 256; a++) {
          final one = [a];
          expect(toBase45(one), _refEncode(one), reason: '$one');
          for (int b = 0; b < 256; b++) {
            final two = [a, b];
            final want = _refEncode(two);
            expect(toBase45(two), want, reason: '$two');
            expect(toBase45(Uint8List.fromList(two)), want, reason: '$two');
            expect(fromBase45(want), two, reason: want);
          }
        }
      });
      test('every 2- and 3-character string vs the RFC 9285 formula', () {
        int valid = 0;
        for (final x in _alphabet.split('')) {
          for (final y in _alphabet.split('')) {
            var g = '$x$y';
            var want = _refDecodeGroup(g);
            expect(tryFromBase45(g), want, reason: g);
            if (want != null) valid++;
            for (final z in _alphabet.split('')) {
              g = '$x$y$z';
              want = _refDecodeGroup(g);
              expect(tryFromBase45(g), want, reason: g);
              expect(_tryDecodeBytes(g), want, reason: g);
              if (want != null) valid++;
            }
          }
        }
        expect(valid, 256 + 65536);
      });
      test('random input vs the RFC 9285 formula', () {
        for (int i = 0; i < 200; i++) {
          final b = randomBytes(i % 70);
          final want = _refEncode(b);
          expect(toBase45(b), want, reason: '$b');
          expect(toBase45(b.toList()), want, reason: '$b');
          expect(fromBase45(want), b);
          expect(_tryDecodeBytes(want), b);
        }
      });
    });
  });
}
