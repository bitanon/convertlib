// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:convert' as cvt;
import 'dart:typed_data';

import 'package:convertlib/convertlib.dart';
import 'package:test/test.dart';

import 'utils.dart';

// Expected values: the RFC 4648 section 10 vectors (the URL-safe alphabet
// gives the same output for them), RFC 3501 section 5.1.3 for imap, and
// `dart:convert` for the URL-safe characters. The standard, URL-safe, MIME
// and PEM variants against dart:convert are in compare/; MIME and PEM line
// wrapping in base64_mime_test.dart.

/// RFC 4648 section 10: [input, padded, unpadded].
const _rfc4648 = [
  ['', '', ''],
  ['f', 'Zg==', 'Zg'],
  ['fo', 'Zm8=', 'Zm8'],
  ['foo', 'Zm9v', 'Zm9v'],
  ['foob', 'Zm9vYg==', 'Zm9vYg'],
  ['fooba', 'Zm9vYmE=', 'Zm9vYmE'],
  ['foobar', 'Zm9vYmFy', 'Zm9vYmFy'],
];

/// RFC 3501 section 5.1.3 gives the mailbox name
/// "~peter/mail/&U,BTFw-/&ZeVnLIqe-", whose encoded runs are the UTF-16
/// code units (big-endian) of U+53F0 U+5317 and U+65E5 U+672C U+8A9E.
const _taipei = [0x53, 0xF0, 0x53, 0x17];
const _nihongo = [0x65, 0xE5, 0x67, 0x2C, 0x8A, 0x9E];

void main() {
  group('Base-64 encoding known answers', () {
    for (final v in _rfc4648) {
      test('RFC 4648 "${v[0]}" -> "${v[1]}", unpadded "${v[2]}"', () {
        expect(toBase64(v[0].codeUnits), v[1]);
        expect(toBase64(v[0].codeUnits, padding: false), v[2]);
        expect(toBase64(v[0].codeUnits, url: true), v[1]);
        expect(toBase64(v[0].codeUnits, url: true, padding: false), v[2]);
      });
    }

    test('[0, 0, 0, 0] -> "AAAAAA==", unpadded "AAAAAA"', () {
      expect(toBase64([0, 0, 0, 0]), 'AAAAAA==');
      expect(toBase64([0, 0, 0, 0], padding: false), 'AAAAAA');
    });

    test('URL-safe [0, 0, 0] -> "AAAA"', () {
      expect(toBase64([0, 0, 0], url: true), 'AAAA');
    });

    // The "foobar" family never emits `+` or `/`, so it cannot exercise the
    // URL-safe alphabet's `-` (index 62) and `_` (index 63). These inputs
    // give `+`/`/` in standard Base-64 and must give `-`/`_` URL-safe.
    for (final b in const [
      [0xFF, 0xFF, 0xFF], // "////" -> "____"
      [0xFB, 0xF0], // "+/A=" -> "-_A="
      [0x03, 0xEF, 0xFF], // "A+//" -> "A-__"
    ]) {
      test('URL-safe $b matches dart:convert base64Url, no + or /', () {
        final url = toBase64(b, url: true);
        expect(url, cvt.base64Url.encode(b));
        expect(url, isNot(contains('+')));
        expect(url, isNot(contains('/')));
      });
    }

    test('imap U+53F0 U+5317 -> "U,BTFw"', () {
      expect(toBase64(_taipei, codec: Base64Codec.imap), 'U,BTFw');
    });

    test('imap U+65E5 U+672C U+8A9E -> "ZeVnLIqe"', () {
      expect(toBase64(_nihongo, codec: Base64Codec.imap), 'ZeVnLIqe');
    });
  });

  group('Base-64 decoding known answers', () {
    for (final v in _rfc4648) {
      test('RFC 4648 "${v[1]}" and "${v[2]}" -> "${v[0]}"', () {
        expect(fromBase64(v[1]), v[0].codeUnits);
        expect(fromBase64(v[2]), v[0].codeUnits);
      });
    }

    test('"AAAAAA==" and "AAAAAA" -> [0, 0, 0, 0]', () {
      expect(fromBase64('AAAAAA=='), [0, 0, 0, 0]);
      expect(fromBase64('AAAAAA'), [0, 0, 0, 0]);
    });

    for (final b in const [
      [0xFF, 0xFF, 0xFF],
      [0xFB, 0xF0],
      [0x03, 0xEF, 0xFF],
    ]) {
      test('dart:convert base64Url of $b decodes', () {
        expect(fromBase64(cvt.base64Url.encode(b)), b);
      });
    }

    test('imap "U,BTFw" -> U+53F0 U+5317', () {
      expect(fromBase64('U,BTFw', codec: Base64Codec.imap), _taipei);
    });

    test('imap "ZeVnLIqe" -> U+65E5 U+672C U+8A9E', () {
      expect(fromBase64('ZeVnLIqe', codec: Base64Codec.imap), _nihongo);
    });

    // PHC strings (argon2 and others) store salts and hashes unpadded.
    for (final phc in const [
      'gZiV/M1gPc22ElAH/Jh1Hw', // 16 bytes
      'CWOrkoo7oJBQ/iyh7uJ0LO2aLEfrHwTWllSAxT0zRno', // 32 bytes
    ]) {
      test('PHC string "$phc" decodes and encodes back unpadded', () {
        final bytes = fromBase64(phc, padding: false);
        expect(bytes, cvt.base64.decode(cvt.base64.normalize(phc)));
        expect(toBase64(bytes, padding: false), phc);
      });
    }
  });

  group('Base-64 alphabet matches the spec', () {
    String alpha64(Base64Codec c) => String.fromCharCodes(
        List.generate(64, (v) => c.encoder.convert([v << 2])[0]));
    test('base64 standard', () {
      expect(
          alpha64(Base64Codec.standard),
          'ABCDEFGHIJKLMNOPQRSTUVWXYZ'
          'abcdefghijklmnopqrstuvwxyz0123456789+/');
    });
    test('base64 urlSafe', () {
      expect(
          alpha64(Base64Codec.urlSafe),
          'ABCDEFGHIJKLMNOPQRSTUVWXYZ'
          'abcdefghijklmnopqrstuvwxyz0123456789-_');
    });
    test('base64 bcrypt', () {
      expect(
          alpha64(Base64Codec.bcrypt),
          './ABCDEFGHIJKLMNOPQRSTUVWXYZ'
          'abcdefghijklmnopqrstuvwxyz0123456789');
    });
    test('base64 imap', () {
      expect(
          alpha64(Base64Codec.imap),
          'ABCDEFGHIJKLMNOPQRSTUVWXYZ'
          'abcdefghijklmnopqrstuvwxyz0123456789+,');
    });
    test('base64 mime and pem', () {
      for (final c in [Base64Codec.mime, Base64Codec.pem]) {
        expect(
            alpha64(c),
            'ABCDEFGHIJKLMNOPQRSTUVWXYZ'
            'abcdefghijklmnopqrstuvwxyz0123456789+/');
      }
    });
  });

  group('Base-64 round trip', () {
    for (final (name, encode, decode) in [
      ('padded', (List<int> b) => toBase64(b), (String s) => fromBase64(s)),
      (
        'unpadded',
        (List<int> b) => toBase64(b, padding: false),
        (String s) => fromBase64(s)
      ),
      (
        'URL-safe padded',
        (List<int> b) => toBase64(b, url: true),
        (String s) => fromBase64(s)
      ),
      (
        'URL-safe unpadded',
        (List<int> b) => toBase64(b, url: true, padding: false),
        (String s) => fromBase64(s)
      ),
      (
        'bcrypt',
        (List<int> b) => toBase64(b, codec: Base64Codec.bcrypt),
        (String s) => fromBase64(s, codec: Base64Codec.bcrypt)
      ),
      (
        'imap',
        (List<int> b) => toBase64(b, codec: Base64Codec.imap),
        (String s) => fromBase64(s, codec: Base64Codec.imap)
      ),
    ]) {
      test(name, () {
        for (int i = 0; i < 100; ++i) {
          var b = randomBytes(i);
          expect(decode(encode(b)), b, reason: 'length $i');
        }
      });
    }
  });

  group('Base-64 paths agree', () {
    test('parameter overrides: codec: beats url, padding: still applies', () {
      const inp = [0x3, 0xF1];
      expect(toBase64(inp), 'A/E=');
      expect(toBase64(inp, codec: Base64Codec.standard), 'A/E=');
      expect(toBase64(inp, codec: Base64Codec.standard, padding: false), 'A/E');
      expect(toBase64(inp, codec: Base64Codec.standard, url: true), 'A/E=');
      expect(
          toBase64(inp, codec: Base64Codec.standard, padding: false, url: true),
          'A/E');
    });

    test('parameter overrides: imap ignores url and padding', () {
      expect(
          toBase64(_taipei, codec: Base64Codec.imap, url: true, padding: true),
          'U,BTFw');
    });

    test('input types agree: toBase64(b)', () {
      expectInputTypesAgree((b) => toBase64(b));
      expectInputTypesAgree((b) => toBase64(b, url: true, padding: false));
    });
  });

  group('Base-64 lenient decoding (documented)', () {
    // The standard and URL-safe codecs share one RFC-4648 decode table that
    // maps both `+`/`/` and `-`/`_`, so either alphabet decodes with either
    // codec. Expected bytes come from `dart:convert`.
    test('the standard codec decodes URL-safe (- and _) input', () {
      for (int i = 0; i < 100; ++i) {
        var b = randomBytes(i);
        expect(fromBase64(cvt.base64Url.encode(b)), b, reason: 'length $i');
      }
    });

    test('the URL-safe codec decodes standard (+ and /) input', () {
      for (int i = 0; i < 100; ++i) {
        var b = randomBytes(i);
        expect(fromBase64(cvt.base64.encode(b), codec: Base64Codec.urlSafe), b,
            reason: 'length $i');
      }
    });

    test('"____" with the standard codec, "////" with URL-safe', () {
      // [0xFF, 0xFF, 0xFF] is "////" standard and "____" URL-safe.
      expect(fromBase64('____'), [0xFF, 0xFF, 0xFF]);
      expect(
          fromBase64('////', codec: Base64Codec.urlSafe), [0xFF, 0xFF, 0xFF]);
    });

    // The fromBase64 dartdoc examples. dart:convert rejects all but `Zg==`.
    test('any number of trailing padding characters', () {
      for (final s in ['Zg', 'Zg=', 'Zg==', 'Zg===']) {
        expect(fromBase64(s), [0x66], reason: s);
      }
    });

    test('leftover zero bits are discarded', () {
      expect(fromBase64('A'), <int>[]);
      expect(fromBase64('AAAAA'), [0, 0, 0]);
    });
  });

  group('Base-64 rejection', () {
    for (final (input, message) in const [
      ('Hashlib!', 'Invalid character 33 at 7'),
      ('a.10', 'Invalid character 46 at 1'),
      ('s*methings', 'Invalid character 42 at 1'),
      ('Zg==Zg==', 'Invalid character 61 at 2'),
    ]) {
      test('"$input" throws "$message"', () {
        expect(() => fromBase64(input),
            throwsWith<FormatException>('FormatException: $message'));
      });
    }

    // Each way to be invalid: outside the alphabet (*, and 128, which is
    // inside the decoding table), above the table, negative, and 0x141,
    // which is 'A' in its low 8 bits. The message names the element and its
    // own position, in any place of a whole group of 4 or of the last
    // partial group, and before the invalid length of 1, 5 or 9 elements.
    for (final y in const [0x2A, 0x80, 0xFF, -1, 0x141]) {
      test('$y throws "Invalid character $y at" its position', () {
        final decoder = Base64Codec.standard.decoder;
        for (var n = 1; n <= 12; n++) {
          for (var at = 0; at < n; at++) {
            final input = List.filled(n, 0x41)..[at] = y;
            final message = 'FormatException: Invalid character $y at $at';
            expect(() => decoder.convert(input),
                throwsWith<FormatException>(message),
                reason: 'n=$n');
            if (y >= 0 && y <= 0xFF) {
              expect(() => decoder.convert(Uint8List.fromList(input)),
                  throwsWith<FormatException>(message),
                  reason: 'Uint8List n=$n');
            }
          }
        }
      });
    }

    for (final input in ['H', 'Ha', 'HaB', 'Hashl', 'Hashli', 'Hashlib']) {
      test('"$input": invalid length or non-zero trailing bits', () {
        expect(
            () => fromBase64(input),
            throwsWith<FormatException>(
                'FormatException: Invalid length or non-zero trailing bits'));
      });
    }

    test('imap rejects / in place of ,', () {
      expect(
          () => fromBase64('U/BTFw', codec: Base64Codec.imap),
          throwsWith<FormatException>(
              'FormatException: Invalid character 47 at 1'));
    });

    test('imap rejects = padding', () {
      expect(
          () => fromBase64('Zg==', codec: Base64Codec.imap),
          throwsWith<FormatException>(
              'FormatException: Invalid character 61 at 2'));
    });

    test('imap rejects an invalid length', () {
      expect(
          () => fromBase64('B', codec: Base64Codec.imap),
          throwsWith<FormatException>(
              'FormatException: Invalid length or non-zero trailing bits'));
    });

    // Every 6-bit word indexes the alphabet, so a shorter one is refused
    // before any input is read.
    test('an alphabet of fewer than 64 characters', () {
      final encoder = Base64Encoder(alphabet: List.filled(63, 0x41));
      for (final input in [<int>[], List.filled(3, 0xFF)]) {
        expect(
            () => encoder.convert(input),
            throwsWith<ArgumentError>('Invalid argument (alphabet): '
                'should have at least 64 characters: 63'),
            reason: '$input');
      }
    });
  });
}
