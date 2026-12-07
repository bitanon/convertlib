// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

// Base-64 against outside references: other packages, dart:convert and
// dart:core, or the spec's own algorithm written out.

import 'dart:convert' as cvt;

import 'package:convertlib/convertlib.dart';
import 'package:test/test.dart';

import '../utils.dart';
import 'fuzz.dart';

void main() {
  group('Base-64 vs references, random inputs (seed=$seed)', () {
    final rng = seeded();

    test('base64 vs dart:convert', () {
      for (int i = 0; i < rounds; ++i) {
        var b = rndBytes(rng, rng.nextInt(65));
        expect(toBase64(b), cvt.base64.encode(b), reason: 'round=$i input=$b');
        expect(toBase64(b, url: true), cvt.base64Url.encode(b),
            reason: 'round=$i input=$b');
        expect(fromBase64(cvt.base64.encode(b)), b, reason: 'round=$i');
      }
    });

    test('base64 imap vs dart:convert', () {
      // RFC 3501: standard Base-64 with `,` for `/` and no padding.
      for (int i = 0; i < rounds; ++i) {
        var b = rndBytes(rng, rng.nextInt(65));
        var ref = cvt.base64.encode(b).replaceAll('/', ',').replaceAll('=', '');
        expect(toBase64(b, codec: Base64Codec.imap), ref,
            reason: 'round=$i input=$b');
        expect(fromBase64(ref, codec: Base64Codec.imap), b, reason: 'round=$i');
      }
    });
  });

  group('Base-64 vs dart:convert, every length to 99', () {
    for (final url in [false, true]) {
      final ref = url ? cvt.base64Url : cvt.base64;
      final name = url ? 'URL-safe' : 'standard';
      test('$name, padded and unpadded', () {
        for (int i = 0; i < 100; ++i) {
          final b = randomBytes(i);
          final padded = ref.encode(b);
          final unpadded = padded.replaceAll('=', '');
          expect(toBase64(b, url: url), padded, reason: 'length $i');
          expect(toBase64(b, url: url, padding: false), unpadded,
              reason: 'length $i');
          expect(fromBase64(padded), b, reason: 'length $i');
          expect(fromBase64(unpadded), b, reason: 'length $i');
        }
      });
    }
  });
}
