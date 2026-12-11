// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'package:base_codecs/base_codecs.dart' as base_codecs;
import 'package:convertlib/convertlib.dart';
import 'package:test/test.dart';

import 'utils.dart';

// Expected values: the test vectors of draft-msporny-base58-03, section 5
// (https://datatracker.ietf.org/doc/html/draft-msporny-base58-03), and the
// `base_codecs` package for the other variants and the RFC 4648 strings.

void main() {
  group('Base-58 encoding known answers', () {
    // draft-msporny-base58-03, section 5.
    test('"Hello World!" -> 2NEpo7TZRRrLZSi2U', () {
      expect(toBase58('Hello World!'.codeUnits), '2NEpo7TZRRrLZSi2U');
    });
    test('"The quick brown fox..." -> USm3fpXnKG5EUBx2...', () {
      expect(
        toBase58('The quick brown fox jumps over the lazy dog.'.codeUnits),
        'USm3fpXnKG5EUBx2ndxBDMPVciP5hGey2Jh4NDv6gmeo1LkMeiKrLJUUBk6Z',
      );
    });
    test('0x0000287fb4cd -> 11233QC4', () {
      expect(toBase58([0x00, 0x00, 0x28, 0x7f, 0xb4, 0xcd]), '11233QC4');
    });
    for (final c in [
      ['', ''],
      ['f', '2m'],
      ['fo', '8o8'],
      ['foo', 'bQbp'],
      ['foob', '3csAg9'],
      ['fooba', 'CZJRhmz'],
      ['foobar', 't1Zv2yaZ'],
    ]) {
      test('${c[0]} -> ${c[1]}', () {
        expect(toBase58(c[0].codeUnits), c[1]);
        expect(toBase58Bytes(c[0].codeUnits), c[1].codeUnits);
      });
    }
    test('zero bytes are leading 1s', () {
      expect(toBase58([0]), '1');
      expect(toBase58([0, 0, 0]), '111');
      expect(toBase58([0, 0, 1]), '112');
    });
    test('uses only the low 8 bits of each element', () {
      expect(toBase58([0x166, 0x16F]), toBase58([0x66, 0x6F]));
    });
    // Every digit position: 58^k - 1 and 58^k, which cross a limb of four
    // digits at k = 4.
    test('powers of 58 match BigInt', () {
      for (int k = 1; k <= 12; k++) {
        // 58^k - 1 has k digits (all `z`), and 58^k has k + 1 (`2` then 1s).
        for (final c in [
          [BigInt.from(58).pow(k) - BigInt.one, k],
          [BigInt.from(58).pow(k), k + 1],
        ]) {
          final v = c[0] as BigInt;
          final bytes = fromBigInt(v, msbFirst: true);
          expect(toBase58(bytes).length, c[1], reason: '$v');
          expect(toBase58(bytes), base_codecs.base58BitcoinEncode(bytes),
              reason: '$v');
        }
      }
    });
  });

  group('Base-58 decoding known answers', () {
    test('2NEpo7TZRRrLZSi2U -> "Hello World!"', () {
      expect(fromBase58('2NEpo7TZRRrLZSi2U'), 'Hello World!'.codeUnits);
    });
    test('11233QC4 -> 0x0000287fb4cd', () {
      expect(fromBase58('11233QC4'), [0x00, 0x00, 0x28, 0x7f, 0xb4, 0xcd]);
    });
    test('t1Zv2yaZ -> foobar', () {
      expect(fromBase58('t1Zv2yaZ'), 'foobar'.codeUnits);
    });
    test('"" -> []', () {
      expect(fromBase58(''), <int>[]);
    });
    test('leading 1s are zero bytes', () {
      expect(fromBase58('1'), [0]);
      expect(fromBase58('111'), [0, 0, 0]);
      expect(fromBase58('112'), [0, 0, 1]);
    });
    test('is case-sensitive', () {
      expect(fromBase58('2m'), 'f'.codeUnits);
      expect(fromBase58('2M'), isNot('f'.codeUnits));
    });
    test('flickr and ripple', () {
      expect(fromBase58('T1yV2Yzy', codec: Base58Codec.flickr),
          'foobar'.codeUnits);
      expect(fromBase58('trZvpy2Z', codec: Base58Codec.ripple),
          'foobar'.codeUnits);
      // Ripple's zero digit is `r`.
      expect(fromBase58('rrp', codec: Base58Codec.ripple), [0, 0, 1]);
    });
  });

  group('Base-58 alphabet matches the spec', () {
    // A single byte below 58 encodes to the one digit of that value.
    // Expected strings: draft-msporny-base58-03 for Bitcoin, Wikipedia
    // "Binary-to-text encoding" for Flickr, and the XRP Ledger documentation
    // for Ripple.
    String alpha58(Base58Codec c) => String.fromCharCodes(
        List.generate(58, (v) => c.encoder.convert([v])[0]));

    test('base58 bitcoin', () {
      expect(alpha58(Base58Codec.standard),
          '123456789ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz');
    });
    test('base58 flickr', () {
      expect(alpha58(Base58Codec.flickr),
          '123456789abcdefghijkmnopqrstuvwxyzABCDEFGHJKLMNPQRSTUVWXYZ');
    });
    test('base58 ripple', () {
      expect(alpha58(Base58Codec.ripple),
          'rpshnaf39wBUDNEGHJKLM4PQRST7VWXYZ2bcdeCg65jkm8oFqi1tuvAxyz');
    });
  });

  group('Base-58 round trip', () {
    for (final e in {
      'standard': Base58Codec.standard,
      'flickr': Base58Codec.flickr,
      'ripple': Base58Codec.ripple,
    }.entries) {
      test(e.key, () {
        for (int i = 0; i < 100; ++i) {
          final b = randomBytes(i);
          // Some leading zeros, which encode as the first character.
          if (i % 5 == 0 && i > 0) b.fillRange(0, i ~/ 5, 0);
          final r = toBase58(b, codec: e.value);
          expect(fromBase58(r, codec: e.value), equals(b), reason: '$b');
        }
      });
    }
  });

  group('Base-58 paths agree', () {
    test('parameter overrides', () {
      final s = 'foobar'.codeUnits;
      expect(toBase58(s), 't1Zv2yaZ');
      expect(toBase58(s, codec: Base58Codec.flickr), 'T1yV2Yzy');
      expect(toBase58(s, codec: Base58Codec.ripple), 'trZvpy2Z');
      expect(fromBase58('T1yV2Yzy', codec: Base58Codec.flickr), s);
      expect(toBase58Bytes(s, codec: Base58Codec.ripple), 'trZvpy2Z'.codeUnits);
    });

    test('input types agree: toBase58(b)', () {
      expectInputTypesAgree((b) => toBase58(b));
    });
  });

  group('Base-58 rejection', () {
    // 0, O, I, and l are left out of the Bitcoin alphabet.
    for (final (s, message) in [
      ('0', 'FormatException: Invalid character 48 at 0'),
      ('O', 'FormatException: Invalid character 79 at 0'),
      ('I', 'FormatException: Invalid character 73 at 0'),
      ('l', 'FormatException: Invalid character 108 at 0'),
      ('2m0', 'FormatException: Invalid character 48 at 2'),
      ('1O', 'FormatException: Invalid character 79 at 1'),
      ('+', 'FormatException: Invalid character 43 at 0'),
      (' 2m', 'FormatException: Invalid character 32 at 0'),
      ('ı', 'FormatException: Invalid character 305 at 0'),
    ]) {
      test('"$s"', () {
        expect(() => fromBase58(s), throwsWith<FormatException>(message));
        expect(tryFromBase58(s), isNull);
      });
    }
    test('error names the character and position', () {
      expect(
        () => fromBase58('2mIx'),
        throwsWith<FormatException>(
            'FormatException: Invalid character 73 at 2'),
      );
    });
    test('decoder rejects codes outside the table', () {
      final d = Base58Codec.standard.decoder;
      expect(
          () => d.convert([-1]),
          throwsWith<FormatException>(
              'FormatException: Invalid character -1 at 0'));
      expect(
          () => d.convert([0x31, 0x1000]),
          throwsWith<FormatException>(
              'FormatException: Invalid character 4096 at 1'));
    });
    test('valid input is not null', () {
      expect(tryFromBase58('2m'), 'f'.codeUnits);
    });
  });
}
