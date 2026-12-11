// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:convert' as cvt;

import 'package:convertlib/convertlib.dart';
import 'package:test/test.dart';

import 'fixtures/multibase_vectors.dart';

import 'utils.dart';

Multibase _byCode(String code) =>
    Multibase.values.firstWhere((b) => b.code == code);

void main() {
  final yesMani = 'yes mani !'.codeUnits;

  group('Multibase encoding known answers', () {
    void check(List<(String, String)> vectors, List<int> input) {
      for (final v in vectors) {
        expect(toMultibase(input, _byCode(v.$1)), v.$2, reason: v.$1);
      }
    }

    test('official basic vectors', () => check(multibaseBasic, yesMani));
    test('official leading zero vectors', () {
      check(multibaseLeadingZero, [0, ...yesMani]);
    });
    test('official two leading zeros vectors', () {
      check(multibaseTwoLeadingZeros, [0, 0, ...yesMani]);
    });

    test('the vectors cover every encoding but base45', () {
      final covered = {for (final v in multibaseBasic) v.$1};
      expect(
        [
          for (final b in Multibase.values)
            if (!covered.contains(b.code)) b
        ],
        [Multibase.base45],
      );
    });

    test('base45 is the Base-45 of RFC 9285', () {
      // RFC 9285, section 4.4: "AB" is "BB8", and "Hello!!" is "%69 VD92EX0"
      expect(toMultibase('AB'.codeUnits, Multibase.base45), 'RBB8');
      expect(
          toMultibase('Hello!!'.codeUnits, Multibase.base45), 'R%69 VD92EX0');
    });

    test('an empty input is the prefix alone', () {
      for (final b in Multibase.values) {
        expect(toMultibase(const [], b), b.prefix);
        expect(fromMultibase(b.prefix), isEmpty);
      }
    });
  });

  group('Multibase decoding known answers', () {
    void check(List<(String, String)> vectors, List<int> output) {
      for (final v in vectors) {
        expect(fromMultibase(v.$2), output, reason: v.$1);
        expect(Multibase.of(v.$2), _byCode(v.$1), reason: v.$1);
      }
    }

    test('official basic vectors', () => check(multibaseBasic, yesMani));
    test('official leading zero vectors', () {
      check(multibaseLeadingZero, [0, ...yesMani]);
    });
    test('official two leading zeros vectors', () {
      check(multibaseTwoLeadingZeros, [0, 0, ...yesMani]);
    });
    test('official case insensitivity vectors', () {
      check(multibaseCaseInsensitivity, 'hello world'.codeUnits);
    });
  });

  group('Multibase the multibase table', () {
    test('prefixes and names, in table order', () {
      expect([for (final b in Multibase.values) (b.prefix, b.code)],
          multibaseTable);
    });

    test('Multibase.of finds the encoding from the first character', () {
      for (final b in Multibase.values) {
        expect(Multibase.of('${b.prefix}rest'), b);
        expect(Multibase.of(b.prefix), b);
      }
      // reserved (`1`, `Q`, `/`), proquint (`p`), and not in the table
      for (final s in ['', '1', 'Q', '/', 'p', 'x', ' ']) {
        expect(Multibase.of(s), isNull, reason: cvt.jsonEncode(s));
      }
      expect(Multibase.of(String.fromCharCode(0)), isNull);
      expect(Multibase.of(String.fromCharCodes([0xD83D, 0xDE80])), isNull);
    });
  });

  group('Multibase round trip', () {
    for (final b in Multibase.values) {
      test(b.code, () {
        for (int n = 0; n < 100; n++) {
          final input = randomBytes(n);
          final text = toMultibase(input, b);
          expect(text.startsWith(b.prefix), isTrue);
          expect(fromMultibase(text), input, reason: '$n: $text');
          expect(b.decode(text), input);
        }
      });
    }
  });

  group('Multibase paths agree', () {
    test('bases that hold the encoding decode as without them', () {
      for (final base in Multibase.values) {
        final text = toMultibase(yesMani, base);
        expect(fromMultibase(text, bases: [base]), fromMultibase(text),
            reason: base.code);
        expect(tryFromMultibase(text, bases: Multibase.values), yesMani,
            reason: base.code);
      }
    });

    test('input types agree: toMultibase(b, Multibase.base58Btc)', () {
      expectInputTypesAgree((b) => toMultibase(b, Multibase.base58Btc));
    });
  });

  group('Multibase rejection', () {
    test('an empty text or an unknown prefix', () {
      for (final s in ['', '1rest', 'Qrest', '/rest', 'prest', 'xrest']) {
        final message =
            s.isEmpty ? 'Empty multibase text' : 'Unknown multibase prefix';
        expect(() => fromMultibase(s),
            throwsWith<FormatException>('FormatException: $message'),
            reason: cvt.jsonEncode(s));
        expect(tryFromMultibase(s), isNull);
      }
    });

    test('the exception does not hold the input, which may be a secret', () {
      for (final s in ['', '1secret', 'Qsecret']) {
        expect(
            () => fromMultibase(s),
            throwsA(isA<FormatException>()
                .having((e) => e.source, 'source', isNull)
                .having(
                    (e) => e.toString(), 'text', isNot(contains('secret')))),
            reason: cvt.jsonEncode(s));
      }
    });

    test('an encoding outside bases throws before it is decoded', () {
      final text = toMultibase(yesMani, Multibase.base58Btc);
      expect(
          () => fromMultibase(text, bases: {Multibase.base64}),
          throwsWith<FormatException>(
              'FormatException: Multibase base58btc is not accepted'));
      expect(tryFromMultibase(text, bases: const []), isNull);
      // Not decoded: Base-58 of a megabyte takes many seconds.
      final long = 'z${'2' * 1000000}';
      expect(tryFromMultibase(long, bases: [Multibase.base64]), isNull);
      // An unknown prefix is still reported as such.
      expect(
          () => fromMultibase('1abc', bases: Multibase.values),
          throwsWith<FormatException>(
              'FormatException: Unknown multibase prefix'));
    });

    test('decode checks its own prefix', () {
      expect(
          () => Multibase.base16.decode('z7paNL19xttacUY'),
          throwsWith<FormatException>(
              'FormatException: Not base16: the prefix is not f'));
      expect(
          () => Multibase.base16.decode(''),
          throwsWith<FormatException>(
              'FormatException: Not base16: the prefix is not f'));
    });

    test('padding in an encoding without it', () {
      for (final (s, message) in [
        ('vf5in683dc5n6i811=', 'Padding in base32hex, which has none'),
        ('bpfsxgidnmfxgsibb=', 'Invalid character 61 at 16'),
        ('me===', 'Invalid character 61 at 1'),
      ]) {
        expect(() => fromMultibase(s),
            throwsWith<FormatException>('FormatException: $message'),
            reason: s);
      }
      // the padded twins accept it
      expect(fromMultibase('t01smasp0dlgmsq9044======'), [0, ...yesMani]);
    });

    test('a character outside the encoding', () {
      for (final (s, message) in [
        ('02', 'Invalid character 50 at 0'),
        ('78', 'Invalid character 56 at 0'),
        ('9a', 'Invalid character 97 at 0'),
        ('fzz', 'Invalid character 122 at 1'),
        ('b1', 'Invalid character 49 at 0'),
        ('k!', 'Invalid character 33 at 0'),
        ('z0', 'Invalid character 48 at 0'),
        ('m!', 'Invalid character 33 at 0'),
        // two characters: one alone fails the length check first
        ('R~~', 'Invalid character 126 at 0'),
        ('h0', 'Invalid character 48 at 0'),
      ]) {
        expect(() => fromMultibase(s),
            throwsWith<FormatException>('FormatException: $message'),
            reason: s);
      }
    });
  });
}
