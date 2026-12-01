import 'dart:convert' as cvt;

import 'package:convertlib/convertlib.dart';
import 'package:test/test.dart';

import 'utils.dart';

/// Wraps [text] in lines of [n] characters joined by [sep]: the expected
/// layout, built without the code under test.
String wrap(String text, int n, String sep) {
  final lines = <String>[];
  for (int i = 0; i < text.length; i += n) {
    lines.add(text.substring(i, i + n < text.length ? i + n : text.length));
  }
  return lines.join(sep);
}

// Python 3: base64.encodebytes(bytes(range(200))), whose 76-character lines
// are joined here with CRLF and have no line break after the last.
const _mime200 = [
  'AAECAwQFBgcICQoLDA0ODxAREhMUFRYXGBkaGxwdHh8gISIjJCUmJygpKissLS4vMDEyMzQ1Njc4',
  'OTo7PD0+P0BBQkNERUZHSElKS0xNTk9QUVJTVFVWV1hZWltcXV5fYGFiY2RlZmdoaWprbG1ub3Bx',
  'cnN0dXZ3eHl6e3x9fn+AgYKDhIWGh4iJiouMjY6PkJGSk5SVlpeYmZqbnJ2en6ChoqOkpaanqKmq',
  'q6ytrq+wsbKztLW2t7i5uru8vb6/wMHCw8TFxsc=',
];

// Python 3: the body of ssl.DER_cert_to_PEM_cert(bytes(range(200))).
const _pem200 = [
  'AAECAwQFBgcICQoLDA0ODxAREhMUFRYXGBkaGxwdHh8gISIjJCUmJygpKissLS4v',
  'MDEyMzQ1Njc4OTo7PD0+P0BBQkNERUZHSElKS0xNTk9QUVJTVFVWV1hZWltcXV5f',
  'YGFiY2RlZmdoaWprbG1ub3BxcnN0dXZ3eHl6e3x9fn+AgYKDhIWGh4iJiouMjY6P',
  'kJGSk5SVlpeYmZqbnJ2en6ChoqOkpaanqKmqq6ytrq+wsbKztLW2t7i5uru8vb6/',
  'wMHCw8TFxsc=',
];

void main() {
  final bytes200 = List<int>.generate(200, (i) => i);

  group('parameter overrides', () {
    test('codec: beats url and padding', () {
      final input = randomBytes(100);
      final expected = String.fromCharCodes(
          Base64Codec.mime.encoder.convert(input).toList());
      expect(
        toBase64(input, codec: Base64Codec.mime, url: true),
        expected,
      );
      expect(
        fromBase64(expected, codec: Base64Codec.mime, padding: false),
        input,
      );
    });
  });

  group('encoding <-> decoding', () {
    final codecs = {
      'mime': Base64Codec.mime,
      'pem': Base64Codec.pem,
      'wrapped(8, \\n)': Base64Codec.wrapped(8, lineSeparator: '\n'),
      'wrapped(4, "")': Base64Codec.wrapped(4, lineSeparator: ''),
    };
    codecs.forEach((name, codec) {
      test(name, () {
        for (int n = 0; n < 100; n++) {
          final input = randomBytes(n);
          final text = toBase64(input, codec: codec);
          expect(fromBase64(text, codec: codec), input, reason: 'length $n');
        }
      });
    });
  });

  group('encoding', () {
    test('mime of 0..199 matches Python base64.encodebytes', () {
      expect(
          toBase64(bytes200, codec: Base64Codec.mime), _mime200.join('\r\n'));
    });

    test('pem of 0..199 matches Python ssl.DER_cert_to_PEM_cert', () {
      expect(toBase64(bytes200, codec: Base64Codec.pem), _pem200.join('\n'));
    });

    test('RFC 4648 vectors fit on one line', () {
      const vectors = {
        '': '',
        'f': 'Zg==',
        'fo': 'Zm8=',
        'foo': 'Zm9v',
        'foob': 'Zm9vYg==',
        'fooba': 'Zm9vYmE=',
        'foobar': 'Zm9vYmFy',
      };
      vectors.forEach((input, output) {
        expect(toBase64(input.codeUnits, codec: Base64Codec.mime), output);
      });
    });

    test('a line break only between lines', () {
      final codec = Base64Codec.wrapped(4, lineSeparator: '\n');
      expect(toBase64('foo'.codeUnits, codec: codec), 'Zm9v');
      expect(toBase64('foob'.codeUnits, codec: codec), 'Zm9v\nYg==');
      expect(toBase64('foobar'.codeUnits, codec: codec), 'Zm9v\nYmFy');
    });

    test('57 and 58 bytes make one and two MIME lines', () {
      expect(toBase64(randomBytes(57), codec: Base64Codec.mime).length, 76);
      final two = toBase64(randomBytes(58), codec: Base64Codec.mime);
      expect(two.length, 76 + 2 + 4);
      expect(two.substring(76, 78), '\r\n');
    });

    test('toBase64Bytes gives the same characters', () {
      final input = randomBytes(150);
      expect(
        String.fromCharCodes(toBase64Bytes(input, codec: Base64Codec.mime)),
        toBase64(input, codec: Base64Codec.mime),
      );
    });
  });

  group('decoding', () {
    test('mime and pem of 0..199', () {
      expect(
          fromBase64(_mime200.join('\r\n'), codec: Base64Codec.mime), bytes200);
      expect(fromBase64(_pem200.join('\n'), codec: Base64Codec.pem), bytes200);
      // Either codec reads the other's line breaks.
      expect(fromBase64(_pem200.join('\n'), codec: Base64Codec.mime), bytes200);
    });

    // Python 3: base64.b64decode(s, validate=False), which discards the
    // characters outside the alphabet, as RFC 2045 asks.
    const ignored = {
      'Zm9v\r\nYmFy': 'foobar',
      ' Zm9v YmE= ': 'fooba',
      'Zm-9v_Ym!Fy': 'foobar',
      'Z\tm\n9\rv': 'foo',
      'Zm9vYg==\r\n': 'foob',
      'éZm9v€YmFy': 'foobar',
    };
    ignored.forEach((input, output) {
      test('ignores the other characters of ${cvt.jsonEncode(input)}', () {
        expect(fromBase64(input, codec: Base64Codec.mime), output.codeUnits);
      });
    });

    test('ignores values outside 0..255', () {
      expect(
        Base64Codec.mime.decoder.convert([-1, ...'Zm9v'.codeUnits, 0x1FF]),
        'foo'.codeUnits,
      );
    });

    test('accepts any amount of trailing padding', () {
      expect(fromBase64('Zg', codec: Base64Codec.mime), [0x66]);
      expect(fromBase64('Zg===\r\n=', codec: Base64Codec.mime), [0x66]);
    });
  });

  group('invalid input', () {
    test('data after padding', () {
      expect(() => fromBase64('Zg==\r\nZm9v', codec: Base64Codec.mime),
          throwsFormatException);
      expect(tryFromBase64('Zg==Zg==', codec: Base64Codec.pem), isNull);
    });

    test('non-zero trailing bits', () {
      expect(() => fromBase64('Zh==', codec: Base64Codec.mime),
          throwsFormatException);
    });

    test('line length not a positive multiple of 4', () {
      for (final n in [-4, 0, 1, 2, 3, 5, 6, 7, 75, 77]) {
        expect(() => Base64Codec.wrapped(n), throwsArgumentError, reason: '$n');
      }
    });

    test('line separator with alphabet, padding, or non-ASCII', () {
      for (final s in [
        'A',
        '\nz',
        '+',
        '/',
        '=',
        '\u0085',
        String.fromCharCode(0x2028)
      ]) {
        expect(() => Base64Codec.wrapped(76, lineSeparator: s),
            throwsArgumentError,
            reason: cvt.jsonEncode(s));
      }
      for (final s in ['', '\n', '\r\n', ' ', '-', '_', '.']) {
        expect(Base64Codec.wrapped(76, lineSeparator: s), isA<Base64Codec>());
      }
    });
  });

  group('differential', () {
    test('mime matches dart:convert wrapped at 76', () {
      for (int n = 0; n < 300; n += 7) {
        final input = randomBytes(n);
        final expected = wrap(cvt.base64.encode(input), 76, '\r\n');
        expect(toBase64(input, codec: Base64Codec.mime), expected);
        expect(fromBase64(expected, codec: Base64Codec.mime), input);
      }
    });

    test('wrapped matches dart:convert for every line length to 40', () {
      final input = randomBytes(123);
      final plain = cvt.base64.encode(input);
      for (int n = 4; n <= 40; n += 4) {
        final codec = Base64Codec.wrapped(n, lineSeparator: '\n');
        expect(toBase64(input, codec: codec), wrap(plain, n, '\n'),
            reason: '$n');
      }
    });

    test('decoding matches dart:convert after removing whitespace', () {
      for (int n = 0; n < 100; n++) {
        final input = randomBytes(n);
        final text = wrap(cvt.base64.encode(input), 1 + n % 9, ' \n\t');
        expect(fromBase64(text, codec: Base64Codec.mime),
            cvt.base64.decode(text.replaceAll(RegExp(r'\s'), '')));
      }
    });
  });
}
