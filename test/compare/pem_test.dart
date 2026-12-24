// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

// PEM against an outside reference: the block of RFC 7468 written out by
// hand around the Base-64 of dart:convert.

import 'dart:convert' as cvt;

import 'package:convertlib/convertlib.dart';
import 'package:test/test.dart';

import '../fixtures/pem_vectors.dart';
import 'fuzz.dart';

const _labels = [
  '',
  'CERTIFICATE',
  'PRIVATE KEY',
  'RSA PRIVATE KEY',
  'X509 CRL',
  'X.509 CERTIFICATE',
  'A-B C',
];

// RFC 7468, section 2: generators wrap the Base-64 at 64 characters, and
// put the label in the two encapsulation boundaries.
String _refEncode(String label, List<int> bytes) {
  final text = cvt.base64.encode(bytes);
  final lines = <String>['-----BEGIN $label-----'];
  for (int i = 0; i < text.length; i += 64) {
    lines.add(text.substring(i, i + 64 < text.length ? i + 64 : text.length));
  }
  lines.add('-----END $label-----');
  return '${lines.join('\n')}\n';
}

// The lines between the first and the last, joined and decoded.
(String, List<int>) _refDecode(String text) {
  final lines = cvt.LineSplitter.split(text.trim()).toList();
  final label = RegExp(r'^-----BEGIN (.*)-----$').firstMatch(lines.first)![1]!;
  final body = lines.sublist(1, lines.length - 1).join();
  return (label, cvt.base64.decode(body.replaceAll(RegExp(r'\s'), '')));
}

void main() {
  group('PEM vs dart:convert', () {
    test('toPem and fromPem on random bytes', () {
      final rng = seeded();
      for (int r = 0; r < rounds; r++) {
        final bytes = rndBytes(rng, rng.nextInt(400));
        final label = _labels[rng.nextInt(_labels.length)];
        final text = toPem(PemData(label, bytes));
        expect(text, _refEncode(label, bytes), reason: 'round $r');
        final (refLabel, refBytes) = _refDecode(text);
        final data = fromPem(text);
        expect(data.label, refLabel);
        expect(data.bytes, refBytes);
        expect(data.bytes, bytes);
      }
    });

    test('fromPem with white space dropped into the block', () {
      const spaces = [' ', '\t', '\n', '\r\n', '\r', '\x0b', '\x0c'];
      final rng = seeded();
      for (int r = 0; r < rounds; r++) {
        final bytes = rndBytes(rng, rng.nextInt(200));
        final label = _labels[rng.nextInt(_labels.length)];
        final body = cvt.base64.encode(bytes);
        final out = StringBuffer();
        void gap() {
          for (int k = rng.nextInt(3); k > 0; k--) {
            out.write(spaces[rng.nextInt(spaces.length)]);
          }
        }

        gap();
        out.write('-----BEGIN $label-----');
        for (int i = 0; i < body.length; i++) {
          if (rng.nextInt(8) == 0) gap();
          out.write(body[i]);
        }
        gap();
        out.write('-----END $label-----');
        gap();
        final data = fromPem(out.toString());
        expect(data.label, label, reason: 'round $r');
        expect(data.bytes, bytes, reason: 'round $r');
      }
    });

    test('the vectors of RFC 7468 and OpenSSL', () {
      for (final v in pemVectors) {
        final (label, bytes) = _refDecode(v['pem']!);
        final data = fromPem(v['pem']!);
        expect(data.label, label);
        expect(data.bytes, bytes);
        expect(_refEncode(label, bytes), v['pem']);
      }
    });
  });
}
