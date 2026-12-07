// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

// Base-64 MIME against outside references: other packages, dart:convert and
// dart:core, or the spec's own algorithm written out.

import 'dart:convert' as cvt;

import 'package:convertlib/convertlib.dart';
import 'package:test/test.dart';

import '../utils.dart';

String wrap(String text, int n, String sep) {
  final lines = <String>[];
  for (int i = 0; i < text.length; i += n) {
    lines.add(text.substring(i, i + n < text.length ? i + n : text.length));
  }
  return lines.join(sep);
}

void main() {
  group('Base-64 MIME vs references, fixed inputs', () {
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
