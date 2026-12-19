// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:convert' as cvt;
import 'dart:math';

import 'package:convertlib/convertlib.dart';
import 'package:test/test.dart';

import 'fixtures/quoted_printable_vectors.dart';

import 'utils.dart';

List<int> _hex(String hex) => [
      for (int i = 0; i < hex.length; i += 2)
        int.parse(hex.substring(i, i + 2), radix: 16)
    ];

const _crlf = '\r\n';

/// Checks the rules of RFC 2045, section 6.7, on the [encoded] output of
/// [QuotedPrintableCodec.standard] or [QuotedPrintableCodec.binary].
void expectRfc2045(String encoded, {String reason = ''}) {
  final lines = encoded.split(_crlf);
  for (int i = 0; i < lines.length; i++) {
    final line = lines[i];
    final at = '$reason, line $i: ${cvt.jsonEncode(line)}';
    // (5) lines are at most 76 characters, the soft break `=` included
    expect(line.length, lessThanOrEqualTo(76), reason: at);
    // only printable ASCII, space and tab; no bare CR or LF
    for (final c in line.codeUnits) {
      expect(c == 0x09 || (c >= 0x20 && c <= 0x7E), isTrue, reason: at);
    }
    // (3) no space or tab at the end of a line
    if (line.isNotEmpty) {
      expect(line.endsWith(' ') || line.endsWith('\t'), isFalse, reason: at);
    }
    // every `=` starts an escape of 2 uppercase hexadecimal digits, or is
    // the soft line break at the end
    final escapes = RegExp(r'=([0-9A-F]{2})?').allMatches(line);
    for (final m in escapes) {
      if (m.group(1) == null) {
        expect(m.end, line.length, reason: at);
      }
    }
  }
}

void main() {
  group('Quoted-printable whitespace limit', () {
    final codec = QuotedPrintableCodec.withWhitespaceLimit(2);
    final tooLong = throwsWith<FormatException>(
        'FormatException: Whitespace run exceeds 2 characters');

    test('rejects negative limits and allows escapes at zero', () {
      expect(
          () => QuotedPrintableCodec.withWhitespaceLimit(-1),
          throwsWith<ArgumentError>(
              'Invalid argument (maxRunLength): must be non-negative: -1'));
      final zero = QuotedPrintableCodec.withWhitespaceLimit(0);
      expect(fromQuotedPrintable('=20=09', codec: zero), [32, 9]);
      expect(tryFromQuotedPrintable(' ', codec: zero), isNull);
    });

    test('checks the same runs in text, bytes and streams at every cut',
        () async {
      // RFC 2045 section 6.7: keep embedded whitespace, discard it at
      // a line end, and remove soft line breaks.
      for (final entry in {
        'a \tb\t c': 'a \tb\t c',
        'a \t\r\nb': 'a\r\nb',
        'a= \t\r\nb': 'ab',
        'a \t': 'a',
      }.entries) {
        final input = entry.key.codeUnits;
        final expected = entry.value.codeUnits;
        expect(fromQuotedPrintable(entry.key, codec: codec), expected);
        expect(codec.decode(input), expected);
        for (var i = 0; i <= input.length; i++) {
          final chunks = Stream<Iterable<int>>.fromIterable(
              [input.take(i), const <int>[], input.skip(i)]);
          expect(await codec.decoder.bind(chunks).expand((x) => x).toList(),
              expected);
        }
      }
    });

    test('rejects an overlong run even when a line break would drop it', () {
      for (final text in ['a \t b', 'a \t \r\n', 'a= \t \r\nb', ' \t ']) {
        expect(() => fromQuotedPrintable(text, codec: codec), tooLong);
        expect(() => codec.decode(text.codeUnits), tooLong);
        expect(tryFromQuotedPrintable(text, codec: codec), isNull);
        expect(() => fromQuotedPrintable(text), returnsNormally);
      }
    });
  });

  group('Quoted-printable encoding known answers', () {
    test('standard matches Python', () {
      for (final v in quotedPrintableStandardVectors) {
        final input = _hex(v.$1);
        expect(toQuotedPrintable(input), v.$2, reason: v.$1);
        expectRfc2045(v.$2, reason: v.$1);
      }
    });

    test('binary matches Python', () {
      for (final v in quotedPrintableBinaryVectors) {
        expect(toQuotedPrintable(_hex(v.$1), binary: true), v.$2, reason: v.$1);
      }
    });

    test('header matches Python', () {
      for (final v in quotedPrintableHeaderVectors) {
        expect(toQuotedPrintable(_hex(v.$1), header: true), v.$2, reason: v.$1);
      }
    });

    test('RFC 2045 rules', () {
      String qp(String s) => toQuotedPrintable(s.codeUnits);
      // (1) `=` and bytes outside printable ASCII are escaped, uppercase
      expect(qp('a=b'), 'a=3Db');
      expect(qp('ÿ\u0000'), '=FF=00');
      // (3) a space or tab is escaped only where it ends a line
      expect(qp('a b\tc'), 'a b\tc');
      expect(qp('a \r\nb\t'), 'a=20\r\nb=09');
      // (4) CRLF is a line break; a lone CR or LF is escaped
      expect(qp('a\rb\nc\r\n'), 'a=0Db=0Ac\r\n');
      // (5) lines of at most 76 characters
      expect(qp('x' * 76), 'x' * 76);
      expect(qp('x' * 77), '${'x' * 75}=\r\nxx');
      expect(qp('${'x' * 73}='), '${'x' * 73}=3D');
      expect(qp('${'x' * 74}='), '${'x' * 74}=\r\n=3D');
      expect(qp('${'x' * 74}=\r\nx'), '${'x' * 74}=\r\n=3D\r\nx');
      // a line of a single `.` is escaped, as it ends an SMTP message
      expect(qp('.'), '=2E');
      expect(qp('a\r\n.\r\nb'), 'a\r\n=2E\r\nb');
      expect(qp('.a\r\na.'), '.a\r\na.');
    });

    test('binary escapes CRLF', () {
      expect(
          toQuotedPrintable('a\r\nb '.codeUnits, binary: true), 'a=0D=0Ab=20');
    });

    test('header writes a space as _ and escapes ? and _', () {
      expect(toQuotedPrintable('a b?c_d=e'.codeUnits, header: true),
          'a_b=3Fc=5Fd=3De');
      expect(
          toQuotedPrintable(List.filled(100, 0x61), header: true), 'a' * 100);
    });

    test('values outside 0..255 use their low 8 bits', () {
      expect(toQuotedPrintable([0x141, -1]), 'A=FF');
    });

    test('toQuotedPrintableBytes gives the same characters', () {
      final input = randomBytes(300);
      for (final binary in [false, true]) {
        expect(
          String.fromCharCodes(toQuotedPrintableBytes(input, binary: binary)),
          toQuotedPrintable(input, binary: binary),
        );
      }
    });
  });

  group('Quoted-printable decoding known answers', () {
    test('Python vectors decode back', () {
      for (final v in [
        ...quotedPrintableStandardVectors,
        ...quotedPrintableBinaryVectors
      ]) {
        expect(fromQuotedPrintable(v.$2), _hex(v.$1), reason: v.$1);
      }
      for (final v in quotedPrintableHeaderVectors) {
        expect(fromQuotedPrintable(v.$2, header: true), _hex(v.$1),
            reason: v.$1);
      }
    });

    // Python 3 binascii.a2b_qp and quopri.decodestring agree on each of
    // these.
    const python = {
      '=41=42': 'AB',
      '=4a=4B': 'JK',
      'a=\r\nb': 'ab',
      'a=\nb': 'ab',
      'abc=': 'abc',
      'a b': 'a b',
      '=\r\n': '',
      'a\rb': 'a\rb',
      'x =\r\ny': 'x y',
      'caf=C3=A9': 'cafÃ©',
      // a malformed `=` is kept as it is
      '=4': '=4',
      '=G1': '=G1',
      'a=x': 'a=x',
      '= a': '= a',
      '=4=41': '=4A',
    };
    python.forEach((input, output) {
      test('${cvt.jsonEncode(input)} => ${cvt.jsonEncode(output)}', () {
        expect(fromQuotedPrintable(input), output.codeUnits);
      });
    });

    // Python keeps these spaces, but RFC 2045, section 6.7, rule (3) says a
    // decoder must delete the spaces and tabs at the end of a line, and so
    // also after the `=` of a soft line break.
    const rfc = {
      'a  \r\nb': 'a\r\nb',
      'a\t \nb': 'a\nb',
      'a  ': 'a',
      'a=  \r\nb': 'ab',
      'a= \t\nb': 'ab',
      'abc=  ': 'abc',
      // RFC 2045, section 6.7, note (2): keep the `=` and the character
      // after it. Python drops the second `=`.
      '==41': '==41',
      // a CR alone is not a line break, so `=` and the CR are kept
      '=\r': '=\r',
      'a= \rb': 'a= \rb',
    };
    rfc.forEach((input, output) {
      test('${cvt.jsonEncode(input)} => ${cvt.jsonEncode(output)} (RFC)', () {
        expect(fromQuotedPrintable(input), output.codeUnits);
      });
    });

    test('header reads _ as a space and has no soft line breaks', () {
      expect(fromQuotedPrintable('a_b=5F=3f', header: true), 'a b_?'.codeUnits);
      expect(
          fromQuotedPrintable('a=\r\nb ', header: true), 'a=\r\nb '.codeUnits);
      expect(fromQuotedPrintable('==41', header: true), '==41'.codeUnits);
    });

    test('control and non-ASCII characters are kept', () {
      expect(fromQuotedPrintable('\u0000\u007fé'), [0, 0x7F, 0xE9]);
    });
  });

  group('Quoted-printable alphabet matches the spec', () {
    // The bytes each quoted-printable codec writes as they are, followed by
    // `a`, so a space is inside a line and `.` is not a line of its own.
    // Expected strings: RFC 2045, section 6.7, rules (2) and (3), and
    // RFC 2047, section 5 (3), in ASCII order.
    String keptByQP(QuotedPrintableCodec codec) => String.fromCharCodes([
          for (int c = 0; c < 256; c++)
            if (String.fromCharCodes(codec.encoder.convert([c, 0x61])) ==
                String.fromCharCodes([c, 0x61]))
              c,
        ]);
    test('quoted-printable standard and binary', () {
      const want = '\t '
          r"""!"#$%&'()*+,-./0123456789:;<>?@ABCDEFGHIJKLMNOPQRSTUVWXYZ"""
          r"""[\]^_`abcdefghijklmnopqrstuvwxyz{|}~""";
      expect(keptByQP(QuotedPrintableCodec.standard), want);
      expect(keptByQP(QuotedPrintableCodec.binary), want);
    });
    test('quoted-printable header', () {
      expect(keptByQP(QuotedPrintableCodec.header),
          '!*+-/0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz');
    });
  });

  group('Quoted-printable round trip', () {
    final codecs = {
      'standard': QuotedPrintableCodec.standard,
      'binary': QuotedPrintableCodec.binary,
      'header': QuotedPrintableCodec.header,
    };
    codecs.forEach((name, codec) {
      test('$name, random bytes', () {
        for (int n = 0; n < 100; n++) {
          final input = randomBytes(n);
          final text = toQuotedPrintable(input, codec: codec);
          expect(fromQuotedPrintable(text, codec: codec), input,
              reason: 'length $n');
        }
      });
    });

    test('standard, text with CRLF, spaces and dots', () {
      final random = Random();
      const pool = [0x61, 0x20, 0x09, 0x2E, 0x3D, 0x0D, 0x0A, 0xE9];
      for (int n = 0; n < 300; n++) {
        final input = [
          for (int i = 0; i < n; i++) pool[random.nextInt(pool.length)]
        ];
        final text = toQuotedPrintable(input);
        expect(fromQuotedPrintable(text), input, reason: '$input');
        expectRfc2045(text, reason: '$input');
      }
    });
  });

  group('Quoted-printable paths agree', () {
    final input = cvt.utf8.encode('a b\r\nc');
    test('codec: beats binary and header when encoding', () {
      expect(
        toQuotedPrintable(input,
            binary: true, header: true, codec: QuotedPrintableCodec.standard),
        'a b\r\nc',
      );
      expect(
        toQuotedPrintableBytes(input,
            header: true, codec: QuotedPrintableCodec.binary),
        'a b=0D=0Ac'.codeUnits,
      );
    });

    test('header beats binary', () {
      expect(
          toQuotedPrintable(input, binary: true, header: true), 'a_b=0D=0Ac');
    });

    test('codec: beats header when decoding', () {
      expect(
        fromQuotedPrintable('a_b',
            header: true, codec: QuotedPrintableCodec.standard),
        'a_b'.codeUnits,
      );
      expect(
        tryFromQuotedPrintable('a_b', codec: QuotedPrintableCodec.header),
        'a b'.codeUnits,
      );
    });

    test('input types agree: toQuotedPrintable(b)', () {
      expectInputTypesAgree((b) => toQuotedPrintable(b));
    });
  });

  group('Quoted-printable rejection', () {
    for (final codec in [
      QuotedPrintableCodec.standard,
      QuotedPrintableCodec.header,
    ]) {
      test('a character above U+00FF throws', () {
        expect(
            () => fromQuotedPrintable('aĀ', codec: codec),
            throwsWith<FormatException>(
                'FormatException: Invalid character at 1'));
        expect(
            () => fromQuotedPrintable('=Ā', codec: codec),
            throwsWith<FormatException>(
                'FormatException: Invalid character at 1'));
        expect(tryFromQuotedPrintable('€', codec: codec), isNull);
        expect(
            () => codec.decoder.convert([-1]),
            throwsWith<FormatException>(
                'FormatException: Invalid character at 0'));
      });
    }
  });
}
