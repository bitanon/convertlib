// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

// IMAP UTF-7 against outside references: other packages, dart:convert and
// dart:core, or the spec's own algorithm written out.

import 'dart:convert' as cvt;

import 'package:convertlib/convertlib.dart';
import 'package:test/test.dart';

import '../utils.dart';
import 'fuzz.dart';

/// A model of RFC 3501, section 5.1.3, built on `dart:convert`'s Base-64,
/// independent of the codec: printable ASCII stands for itself, `&` is `&-`,
/// and each run of other code units is `&`, the unpadded Base-64 of its
/// UTF-16BE bytes with `,` for `/`, and `-`.
String model(String s) {
  final out = StringBuffer();
  final run = <int>[];
  void flush() {
    if (run.isEmpty) return;
    final b64 = cvt.base64.encode(run).replaceAll('=', '').replaceAll('/', ',');
    out.write('&$b64-');
    run.clear();
  }

  for (final u in s.codeUnits) {
    if (u >= 0x20 && u <= 0x7E) {
      flush();
      out.write(u == 0x26 ? '&-' : String.fromCharCode(u));
    } else {
      run
        ..add(u >> 8)
        ..add(u & 0xFF);
    }
  }
  flush();
  return out.toString();
}

void main() {
  group('IMAP UTF-7 vs references, random inputs (seed=$seed)', () {
    final rng = seeded();

    test('imap utf-7 vs a dart:convert model of RFC 3501', () {
      // Printable ASCII stands for itself, `&` is `&-`, and each run of
      // other code units is `&` + unpadded Base-64 of its UTF-16BE, with `,`
      // for `/`, + `-`.
      String model(String s) {
        final out = StringBuffer();
        final run = <int>[];
        void flush() {
          if (run.isEmpty) return;
          out.write('&');
          out.write(
              cvt.base64.encode(run).replaceAll('=', '').replaceAll('/', ','));
          out.write('-');
          run.clear();
        }

        for (final u in s.codeUnits) {
          if (u >= 0x20 && u <= 0x7E) {
            flush();
            out.write(u == 0x26 ? '&-' : String.fromCharCode(u));
          } else {
            run.addAll([u >> 8, u & 0xFF]);
          }
        }
        flush();
        return out.toString();
      }

      for (int i = 0; i < rounds; ++i) {
        final s = String.fromCharCodes(rndCodePoints(rng, rng.nextInt(20)));
        final want = model(s);
        expect(toImapUtf7(s), want, reason: 'round=$i');
        expect(fromImapUtf7(want), s, reason: 'round=$i $want');
      }
    });
  });

  group('IMAP UTF-7 vs references, fixed inputs', () {
    test('matches a dart:convert model of RFC 3501', () {
      for (int n = 0; n < 500; n++) {
        final s = String.fromCharCodes(randomCodePoints(n % 20));
        final want = model(s);
        expect(toImapUtf7(s), want, reason: cvt.jsonEncode(s));
        expect(fromImapUtf7(want), s, reason: want);
      }
    });
  });
}
