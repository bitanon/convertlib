import 'dart:typed_data';

import 'package:base_codecs/base_codecs.dart' as base_codecs;
import 'package:convertlib/convertlib.dart';
import 'package:test/test.dart';

import './utils.dart';

// Expected values: the test vectors of draft-msporny-base58-03, section 5
// (https://datatracker.ietf.org/doc/html/draft-msporny-base58-03), and the
// `base_codecs` package for the other variants and the RFC 4648 strings.

void main() {
  group('Test base58', () {
    test('parameter overrides', () {
      final s = 'foobar'.codeUnits;
      expect(toBase58(s), 't1Zv2yaZ');
      expect(toBase58(s, codec: Base58Codec.flickr), 'T1yV2Yzy');
      expect(toBase58(s, codec: Base58Codec.ripple), 'trZvpy2Z');
      expect(fromBase58('T1yV2Yzy', codec: Base58Codec.flickr), s);
      expect(toBase58Bytes(s, codec: Base58Codec.ripple), 'trZvpy2Z'.codeUnits);
    });

    group('encoding <-> decoding', () {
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

    group('encoding', () {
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

    group('decoding', () {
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

    group('invalid input', () {
      // 0, O, I, and l are left out of the Bitcoin alphabet.
      for (final s in ['0', 'O', 'I', 'l', '2m0', '1O', '+', ' 2m', 'ı']) {
        test('"$s"', () {
          expect(() => fromBase58(s), throwsFormatException);
          expect(tryFromBase58(s), isNull);
        });
      }
      test('error names the character and position', () {
        expect(
          () => fromBase58('2mIx'),
          throwsA(isA<FormatException>().having(
              (e) => e.message, 'message', 'Invalid character 73 at 2')),
        );
      });
      test('decoder rejects codes outside the table', () {
        final d = Base58Codec.standard.decoder;
        expect(() => d.convert([-1]), throwsFormatException);
        expect(() => d.convert([0x31, 0x1000]), throwsFormatException);
      });
      test('valid input is not null', () {
        expect(tryFromBase58('2m'), 'f'.codeUnits);
      });
    });

    // The reference is base_codecs' encoder. Decoding is checked against the
    // original bytes, not base_codecs' decoder, which fails to roundtrip about
    // 1 in 300 of its own outputs (base_codecs 1.0.1): it decodes
    // `kMN5eDXMAhCV` (Ripple) to `[1, 183, ...]` instead of `[58, 183, ...]`.
    group('differential', () {
      test('standard vs base_codecs', () {
        for (int i = 0; i < 100; ++i) {
          final b = randomBytes(i);
          if (i % 7 == 0 && i > 0) b.fillRange(0, i ~/ 7, 0);
          final r = base_codecs.base58BitcoinEncode(b);
          expect(toBase58(b), r, reason: '$b');
          expect(fromBase58(r), b, reason: r);
        }
      });
      test('flickr vs base_codecs', () {
        for (int i = 0; i < 100; ++i) {
          final b = randomBytes(i);
          final r = base_codecs.base58FlickrEncode(b);
          expect(toBase58(b, codec: Base58Codec.flickr), r, reason: '$b');
          expect(fromBase58(r, codec: Base58Codec.flickr), b, reason: r);
        }
      });
      test('ripple vs base_codecs', () {
        for (int i = 0; i < 100; ++i) {
          final b = randomBytes(i);
          final r = base_codecs.base58RippleEncode(b);
          expect(toBase58(b, codec: Base58Codec.ripple), r, reason: '$b');
          expect(fromBase58(r, codec: Base58Codec.ripple), b, reason: r);
        }
      });
      // Inputs whose base_codecs encoding its own decoder gets wrong. The
      // encodings are from base_codecs, the bytes are the original inputs.
      test('inputs base_codecs fails to roundtrip', () {
        final b1 = [58, 183, 163, 83, 186, 215, 51, 181, 20];
        expect(toBase58(b1, codec: Base58Codec.ripple), 'kMN5eDXMAhCV');
        expect(fromBase58('kMN5eDXMAhCV', codec: Base58Codec.ripple), b1);
        final b2 = [116, 199, 230];
        expect(toBase58(b2, codec: Base58Codec.ripple), 'gNnK');
        expect(fromBase58('gNnK', codec: Base58Codec.ripple), b2);
      });
      test('long input vs base_codecs', () {
        final b = Uint8List.fromList(randomBytes(1000));
        final r = base_codecs.base58BitcoinEncode(b);
        expect(toBase58(b), r);
        expect(fromBase58(r), b);
      });
    });
  });
}
