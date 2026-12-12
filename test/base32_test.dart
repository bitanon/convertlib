// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'package:convertlib/convertlib.dart';
import 'package:test/test.dart';

import 'utils.dart';

void main() {
  group('Base-32 encoding known answers', () {
    group('no padding', () {
      test('"" -> ""', () {
        var s = '';
        var a = toBase32(s.codeUnits, padding: false);
        expect(a, equals(''));
      });
      test('f -> MY', () {
        var s = 'f';
        var a = toBase32(s.codeUnits, padding: false);
        expect(a, equals('MY'));
      });
      test('fo -> MZXQ', () {
        var s = 'fo';
        var a = toBase32(s.codeUnits, padding: false);
        expect(a, equals('MZXQ'));
      });
      test('foo -> MZXW6', () {
        var s = 'foo';
        var a = toBase32(s.codeUnits, padding: false);
        expect(a, equals('MZXW6'));
      });
      test('foob -> MZXW6YQ', () {
        var s = 'foob';
        var a = toBase32(s.codeUnits, padding: false);
        expect(a, equals('MZXW6YQ'));
      });
      test('fooba -> MZXW6YTB', () {
        var s = 'fooba';
        var a = toBase32(s.codeUnits, padding: false);
        expect(a, equals('MZXW6YTB'));
      });
      test('foobar -> MZXW6YTBOI', () {
        var s = 'foobar';
        var a = toBase32(s.codeUnits, padding: false);
        expect(a, equals('MZXW6YTBOI'));
      });
      test('[0, 0, 0] => AAAAA', () {
        var inp = [0, 0, 0];
        var out = "AAAAA";
        var act = toBase32(inp, padding: false);
        expect(act, equals(out));
      });
      test('48656c6c6f21deadbeef -> JBSWY3DPEHPK3PXP', () {
        var encoded = fromHex('48656c6c6f21deadbeef');
        var actual = toBase32(encoded, padding: false);
        expect(actual, equals('JBSWY3DPEHPK3PXP'));
      });
      test('48656c6c6f21deadbe -> JBSWY3DPEHPK3PQ', () {
        var encoded = fromHex('48656c6c6f21deadbe');
        var actual = toBase32(encoded, padding: false);
        expect(actual, equals('JBSWY3DPEHPK3PQ'));
      });
      test('foobar --lower--> mzxw6ytboi', () {
        var text = 'foobar';
        var actual = toBase32(text.codeUnits, padding: false, lower: true);
        expect(actual, equals('mzxw6ytboi'));
      });
      test('48656c6c6f21deadbeef --lower--> jbswy3dpehpk3pxp', () {
        var text = fromHex('48656c6c6f21deadbeef');
        var actual = toBase32(text, padding: false, lower: true);
        expect(actual, equals('jbswy3dpehpk3pxp'));
      });
    });
    group('with padding', () {
      test('f -> MY======', () {
        var s = 'f';
        var r = 'MY======';
        expect(toBase32(s.codeUnits), equals(r));
      });
      test('fo -> MZXQ====', () {
        var s = 'fo';
        var r = 'MZXQ====';
        expect(toBase32(s.codeUnits), equals(r));
      });
      test('foo -> MZXW6===', () {
        var s = 'foo';
        var r = 'MZXW6===';
        expect(toBase32(s.codeUnits), equals(r));
      });
      test('foob -> MZXW6YQ=', () {
        var s = 'foob';
        var r = 'MZXW6YQ=';
        expect(toBase32(s.codeUnits), equals(r));
      });
      test('foobar -> MZXW6YTBOI======', () {
        var s = 'foobar';
        var r = 'MZXW6YTBOI======';
        expect(toBase32(s.codeUnits), equals(r));
      });
      test('48656c6c6f21deadbe -> JBSWY3DPEHPK3PQ=', () {
        var s = String.fromCharCodes(fromHex('48656c6c6f21deadbe'));
        var r = 'JBSWY3DPEHPK3PQ=';
        expect(toBase32(s.codeUnits), equals(r));
      });
      test('[0, 0, 0] => AAAAA===', () {
        var inp = [0, 0, 0];
        var out = "AAAAA===";
        expect(toBase32(inp), equals(out));
      });
    });
  });

  group('Base-32 decoding known answers', () {
    group('no padding', () {
      test('"" -> ""', () {
        var s = '';
        expect(fromBase32(''), equals(s.codeUnits));
      });
      test('MY -> f', () {
        var s = 'f';
        expect(fromBase32('MY'), equals(s.codeUnits));
      });
      test('MZXQ -> fo', () {
        var s = 'fo';
        expect(fromBase32('MZXQ'), equals(s.codeUnits));
      });
      test('MZXW6 -> foo', () {
        var s = 'foo';
        expect(fromBase32('MZXW6'), equals(s.codeUnits));
      });
      test('MZXW6YQ -> foob', () {
        var s = 'foob';
        expect(fromBase32('MZXW6YQ'), equals(s.codeUnits));
      });
      test('MZXW6YTB -> fooba', () {
        var s = 'fooba';
        expect(fromBase32('MZXW6YTB'), equals(s.codeUnits));
      });
      test('MZXW6YTBOI -> foobar', () {
        var s = 'foobar';
        expect(fromBase32('MZXW6YTBOI'), equals(s.codeUnits));
      });
      test('JBSWY3DPEHPK3PXP -> 48656c6c6f21deadbeef', () {
        var decoded = fromBase32('JBSWY3DPEHPK3PXP');
        expect(toHex(decoded), equals('48656c6c6f21deadbeef'));
      });
      test('JBSWY3DPEHPK3PQ -> 48656c6c6f21deadbe', () {
        var decoded = fromBase32('JBSWY3DPEHPK3PQ');
        expect(toHex(decoded), equals('48656c6c6f21deadbe'));
      });
      test('mzxw6ytboi -> foobar', () {
        var s = 'foobar';
        expect(fromBase32('mzxw6ytboi'), equals(s.codeUnits));
      });
      test('jbswy3dpehpk3pxp -> 48656c6c6f21deadbeef', () {
        var decoded = fromBase32('jbswy3dpehpk3pxp');
        expect(toHex(decoded), equals('48656c6c6f21deadbeef'));
      });
      test('jbswy3dpehpk3pq -> 48656c6c6f21deadbe', () {
        var decoded = fromBase32('jbswy3dpehpk3pq');
        expect(toHex(decoded), equals('48656c6c6f21deadbe'));
      });
    });
    group('with padding', () {
      test('MY====== -> f', () {
        var s = 'MY======';
        var r = 'f';
        expect(fromBase32(s), equals(r.codeUnits));
      });
      test('MZXQ==== -> fo', () {
        var s = 'MZXQ====';
        var r = 'fo';
        expect(fromBase32(s), equals(r.codeUnits));
      });
      test('MZXW6=== -> foo', () {
        var s = 'MZXW6===';
        var r = 'foo';
        expect(fromBase32(s), equals(r.codeUnits));
      });
      test('MZXW6YQ= -> foob', () {
        var s = 'MZXW6YQ=';
        var r = 'foob';
        expect(fromBase32(s), equals(r.codeUnits));
      });
      test('MZXW6YTBOI====== -> foobar', () {
        var s = 'MZXW6YTBOI======';
        var r = 'foobar';
        expect(fromBase32(s), equals(r.codeUnits));
      });
      test('JBSWY3DPEHPK3PQ= -> 48656c6c6f21deadbe', () {
        var s = 'JBSWY3DPEHPK3PQ=';
        var r = String.fromCharCodes(fromHex('48656c6c6f21deadbe'));
        expect(fromBase32(s), equals(r.codeUnits));
      });
      test('AAAA => [0, 0, 0]', () {
        var inp = [0, 0, 0];
        var out = "AAAAA===";
        expect(fromBase32(out), equals(inp));
      });
    });
  });

  // RFC 4648 §10 provides these test vectors for the base32hex (extended
  // hex) alphabet. Reached via `Base32Codec.hex`.
  // https://datatracker.ietf.org/doc/html/rfc4648#section-10
  group('Base-32 hex RFC 4648 section 10 known answers', () {
    // Each entry: input ASCII string -> padded base32hex encoding.
    const vectors = <String, String>{
      '': '',
      'f': 'CO======',
      'fo': 'CPNG====',
      'foo': 'CPNMU===',
      'foob': 'CPNMUOG=',
      'fooba': 'CPNMUOJ1',
      'foobar': 'CPNMUOJ1E8======',
    };
    group('encoding (with padding)', () {
      vectors.forEach((input, expected) {
        test('"$input" -> "$expected"', () {
          var a = toBase32(input.codeUnits, codec: Base32Codec.hex);
          expect(a, equals(expected));
        });
      });
    });
    group('encoding (no padding)', () {
      vectors.forEach((input, expected) {
        var unpadded = expected.replaceAll('=', '');
        test('"$input" -> "$unpadded"', () {
          var a = toBase32(
            input.codeUnits,
            codec: Base32Codec.hex,
            padding: false,
          );
          expect(a, equals(unpadded));
        });
      });
    });
    group('decoding (with padding)', () {
      vectors.forEach((input, expected) {
        test('"$expected" -> "$input"', () {
          var a = fromBase32(expected, codec: Base32Codec.hex);
          expect(a, equals(input.codeUnits));
        });
      });
    });
    group('decoding (no padding)', () {
      vectors.forEach((input, expected) {
        var unpadded = expected.replaceAll('=', '');
        test('"$unpadded" -> "$input"', () {
          var a = fromBase32(unpadded, codec: Base32Codec.hex);
          expect(a, equals(input.codeUnits));
        });
      });
    });
  });

  group('Base-32 alphabet matches the spec', () {
    // Encoding each word value once yields the alphabet in order. Expected
    // strings: RFC-4648 for standard/hex variants; Wikipedia "Base32" for
    // crockford, geohash, z-base-32, word-safe; RFC-4648, the OpenBSD
    // bcrypt alphabet, and RFC-3501 (imap) for Base64. Keep these in sync with README.md.
    String alpha32(Base32Codec c) => String.fromCharCodes(
        List.generate(32, (v) => c.encoder.convert([v << 3])[0]));

    test('base32 standard', () {
      expect(alpha32(Base32Codec.standard), 'ABCDEFGHIJKLMNOPQRSTUVWXYZ234567');
    });
    test('base32 lowercase', () {
      expect(
          alpha32(Base32Codec.lowercase), 'abcdefghijklmnopqrstuvwxyz234567');
    });
    test('base32 hex', () {
      expect(alpha32(Base32Codec.hex), '0123456789ABCDEFGHIJKLMNOPQRSTUV');
    });
    test('base32 hexLower', () {
      expect(alpha32(Base32Codec.hexLower), '0123456789abcdefghijklmnopqrstuv');
    });
    test('base32 crockford', () {
      expect(
          alpha32(Base32Codec.crockford), '0123456789ABCDEFGHJKMNPQRSTVWXYZ');
    });
    test('base32 geohash', () {
      expect(alpha32(Base32Codec.geohash), '0123456789bcdefghjkmnpqrstuvwxyz');
    });
    test('base32 z-base-32', () {
      expect(alpha32(Base32Codec.z), 'ybndrfg8ejkmcpqxot1uwisza345h769');
    });
    test('base32 word-safe', () {
      expect(alpha32(Base32Codec.wordSafe), '23456789CFGHJMPQRVWXcfghjmpqrvwx');
    });
  });

  group('Base-32 word-safe known answers', () {
    // Regression: the word-safe tables used to be a copy of z-base-32.
    // Vectors generated by mapping RFC-4648 base32 output through the
    // word-safe alphabet from Wikipedia "Base32" (word-safe[i] = value i).
    test('empty', () {
      expect(toBase32([], codec: Base32Codec.wordSafe), '');
    });
    test('single zero byte', () {
      // 0x00 -> values [0, 0] -> "22", padded to 8 chars
      expect(toBase32([0], codec: Base32Codec.wordSafe), '22======');
      expect(fromBase32('22======', codec: Base32Codec.wordSafe), [0]);
    });
    test('0xFF', () {
      // 0xFF -> values [31, 28] -> "xr", padded to 8 chars
      expect(toBase32([0xFF], codec: Base32Codec.wordSafe), 'xr======');
      expect(fromBase32('xr======', codec: Base32Codec.wordSafe), [0xFF]);
    });
  });

  group('Base-32 round trip', () {
    test('standard', () {
      for (int i = 0; i < 100; ++i) {
        var b = randomBytes(i);
        var r = toBase32(b);
        expect(r.toUpperCase(), equals(r), reason: 'length $i');
        var a = fromBase32(r);
        expect(a, equals(b), reason: 'length $i');
      }
    });
    test('lowercase', () {
      for (int i = 0; i < 100; ++i) {
        var b = randomBytes(i);
        var r = toBase32(b, lower: true);
        expect(r.toLowerCase(), equals(r), reason: 'length $i');
        var a = fromBase32(r);
        expect(a, equals(b), reason: 'length $i');
      }
    });
    test('standard no padding', () {
      for (int i = 0; i < 100; ++i) {
        var b = randomBytes(i);
        var r = toBase32(b, padding: false);
        expect(r.toUpperCase(), equals(r), reason: 'length $i');
        expect(r, isNot(endsWith('=')), reason: 'length $i');
        var a = fromBase32(r);
        expect(a, equals(b), reason: 'length $i');
      }
    });
    test('hex uppercase', () {
      for (int i = 0; i < 100; ++i) {
        var b = randomBytes(i);
        var r = toBase32(b, codec: Base32Codec.hex);
        var a = fromBase32(r, codec: Base32Codec.hex);
        expect(a, equals(b), reason: 'length $i');
      }
    });
    test('hex lowercase', () {
      for (int i = 0; i < 100; ++i) {
        var b = randomBytes(i);
        var r = toBase32(b, codec: Base32Codec.hexLower);
        var a = fromBase32(r, codec: Base32Codec.hexLower);
        expect(a, equals(b), reason: 'length $i');
      }
    });
    test('crockford', () {
      for (int i = 0; i < 100; ++i) {
        var b = randomBytes(i);
        var r = toBase32(b, codec: Base32Codec.crockford);
        expect(r, isNot(endsWith('=')), reason: 'length $i');
        var a = fromBase32(r, codec: Base32Codec.crockford);
        expect(a, equals(b), reason: 'length $i');
      }
    });
    test('geohash', () {
      for (int i = 0; i < 100; ++i) {
        var b = randomBytes(i);
        var r = toBase32(b, codec: Base32Codec.geohash);
        expect(r.toLowerCase(), equals(r), reason: 'length $i');
        var a = fromBase32(r, codec: Base32Codec.geohash);
        expect(a, equals(b), reason: 'length $i');
      }
    });
    test('geohash no padding', () {
      for (int i = 0; i < 100; ++i) {
        var b = randomBytes(i);
        var r = toBase32(b, codec: Base32Codec.geohash, padding: false);
        expect(r, isNot(endsWith('=')), reason: 'length $i');
        var a = fromBase32(r, codec: Base32Codec.geohash);
        expect(a, equals(b), reason: 'length $i');
      }
    });
    test('word-safe', () {
      for (int i = 0; i < 100; ++i) {
        var b = randomBytes(i);
        var r = toBase32(b, codec: Base32Codec.wordSafe);
        var a = fromBase32(r, codec: Base32Codec.wordSafe);
        expect(a, equals(b), reason: 'length $i');
      }
    });
    test('word-safe no padding', () {
      for (int i = 0; i < 100; ++i) {
        var b = randomBytes(i);
        var r = toBase32(b, codec: Base32Codec.wordSafe, padding: false);
        expect(r, isNot(endsWith('=')), reason: 'length $i');
        var a = fromBase32(r, codec: Base32Codec.wordSafe);
        expect(a, equals(b), reason: 'length $i');
      }
    });
    test('z-base-32', () {
      for (int i = 0; i < 100; ++i) {
        var b = randomBytes(i);
        var r = toBase32(b, codec: Base32Codec.z);
        expect(r, isNot(endsWith('=')), reason: 'length $i');
        var a = fromBase32(r, codec: Base32Codec.z);
        expect(a, equals(b), reason: 'length $i');
      }
    });
  });

  group('Base-32 paths agree', () {
    // source: https://github.com/daegalus/dart-base32
    test('parameter overrides', () {
      var s = 'foobar';
      var r = 'MZXW6YTBOI======';
      var np = 'MZXW6YTBOI';
      var a = toBase32(s.codeUnits);
      expect(a, equals(r));
      a = toBase32(
        s.codeUnits,
        codec: Base32Codec.standard,
        padding: false,
      );
      expect(a, equals(np));
      a = toBase32(
        s.codeUnits,
        codec: Base32Codec.standard,
        lower: true,
      );
      expect(a, equals(r));
      a = toBase32(
        s.codeUnits,
        codec: Base32Codec.standard,
        padding: false,
        lower: true,
      );
      expect(a, equals(np));
    });

    test('input types agree: toBase32(b)', () {
      expectInputTypesAgree((b) => toBase32(b));
      expectInputTypesAgree((b) => toBase32(b, codec: Base32Codec.crockford));
    });
  });

  // The fromBase32 dartdoc examples. RFC 4648 would reject `MY=`, `A`, and
  // `AAA`, but decoding is deliberately lenient.
  group('Base-32 lenient decoding (documented)', () {
    test('any number of trailing padding characters', () {
      for (final s in ['MY', 'MY======', 'MY=']) {
        expect(fromBase32(s), [0x66], reason: s);
      }
    });
    test('leftover zero bits are discarded', () {
      expect(fromBase32('A'), <int>[]);
      expect(fromBase32('AAA'), [0]);
    });
  });

  group('Base-32 rejection', () {
    group('with invalid chars', () {
      test('"Error!"', () {
        expect(
          () => fromBase32("Error!"),
          throwsWith<FormatException>(
              'FormatException: Invalid character 33 at 5'),
        );
      });
      test('"-10"', () {
        expect(
          () => fromBase32("-10"),
          throwsWith<FormatException>(
              'FormatException: Invalid character 45 at 0'),
        );
      });
      test('"s*mething"', () {
        expect(
          () => fromBase32("s*mething"),
          throwsWith<FormatException>(
              'FormatException: Invalid character 42 at 1'),
        );
      });
      // Digits 0, 1, 8 and 9 are not part of the RFC 4648 base32 alphabet.
      test('"01" (digit 0 = code 48)', () {
        expect(
          () => fromBase32("01"),
          throwsWith<FormatException>(
              'FormatException: Invalid character 48 at 0'),
        );
      });
      test('"89" (digit 8 = code 56)', () {
        expect(
          () => fromBase32("89"),
          throwsWith<FormatException>(
              'FormatException: Invalid character 56 at 0'),
        );
      });
    });
    group('with invalid length', () {
      // All valid alphabet characters, but the number of characters leaves a
      // non-zero partial word, so decoding reaches the length check. Base-32
      // packs 8 characters into 5 bytes; a tail of 1, 3, or 6 characters
      // (in any group) can never form a whole number of bytes.
      test('"B" (1 char)', () {
        expect(
          () => fromBase32("B"),
          throwsWith<FormatException>(
              'FormatException: Invalid length or non-zero trailing bits'),
        );
      });
      test('"MZX" (3 chars)', () {
        expect(
          () => fromBase32("MZX"),
          throwsWith<FormatException>(
              'FormatException: Invalid length or non-zero trailing bits'),
        );
      });
      test('"MZXW6Y" (6 chars)', () {
        expect(
          () => fromBase32("MZXW6Y"),
          throwsWith<FormatException>(
              'FormatException: Invalid length or non-zero trailing bits'),
        );
      });
      test('"MZXW6YTBO" (full group + 1)', () {
        expect(
          () => fromBase32("MZXW6YTBO"),
          throwsWith<FormatException>(
              'FormatException: Invalid length or non-zero trailing bits'),
        );
      });
      test('"MZXW6YTBOI2" (full group + 3)', () {
        expect(
          () => fromBase32("MZXW6YTBOI2"),
          throwsWith<FormatException>(
              'FormatException: Invalid length or non-zero trailing bits'),
        );
      });
      test('"MZXW6YTBOI2XX2" (full group + 6)', () {
        expect(
          () => fromBase32("MZXW6YTBOI2XX2"),
          throwsWith<FormatException>(
              'FormatException: Invalid length or non-zero trailing bits'),
        );
      });
    });

    // Every 5-bit word indexes the alphabet, so a shorter one is refused
    // before any input is read.
    test('an alphabet of fewer than 32 characters', () {
      final encoder = Base32Encoder(alphabet: List.filled(31, 0x41));
      for (final input in [<int>[], List.filled(5, 0xFF)]) {
        expect(
            () => encoder.convert(input),
            throwsWith<ArgumentError>('Invalid argument (alphabet): '
                'should have at least 32 characters: 31'),
            reason: '$input');
      }
    });
  });
}
