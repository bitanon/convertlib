// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:convertlib/convertlib.dart';
import 'package:test/test.dart';

import 'utils.dart';

// Expected values: the examples of RFC 9285 (section 4.3), and its formula
// (section 4) in the `_ref*` functions below. No Dart package or Python
// standard module implements Base-45, so compare/base45_test.dart compares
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

void main() {
  test('encoding <-> decoding', () {
    for (int i = 0; i < 100; ++i) {
      final b = randomBytes(i);
      final r = toBase45(b);
      expect(r.length, i ~/ 2 * 3 + i % 2 * 2);
      expect(fromBase45(r), equals(b), reason: '$b');
      expect(toBase45Bytes(b), r.codeUnits);
    }
  });

  group('Base-45 encoding known answers', () {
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

  group('Base-45 decoding known answers', () {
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

  group('Base-45 alphabet matches the spec', () {
    // A single byte v below 45 encodes to digit v, then `0`. Expected string:
    // RFC 9285, section 4.2.
    test('base45', () {
      expect(
          String.fromCharCodes(List.generate(
              45, (v) => Base45Codec.standard.encoder.convert([v])[0])),
          r'0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ $%*+-./:');
    });
  });

  group('Base-45 paths agree', () {
    test('parameter overrides', () {
      final s = 'AB'.codeUnits;
      expect(toBase45(s), 'BB8');
      expect(toBase45(s, codec: Base45Codec.standard), 'BB8');
      expect(toBase45Bytes(s, codec: Base45Codec.standard), 'BB8'.codeUnits);
      expect(fromBase45('BB8', codec: Base45Codec.standard), s);
      expect(tryFromBase45('BB8', codec: Base45Codec.standard), s);
    });

    test('input types agree: toBase45(b)', () {
      expectInputTypesAgree((b) => toBase45(b));
    });
  });

  group('Base-45 rejection', () {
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
}
