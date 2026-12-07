// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

// UTF-8 against outside references: other packages, dart:convert and
// dart:core, or the spec's own algorithm written out.

import 'dart:convert' as cvt;

import 'package:convertlib/convertlib.dart';
import 'package:test/test.dart';

import 'fuzz.dart';

void main() {
  group('UTF-8 vs references, random inputs (seed=$seed)', () {
    final rng = seeded();

    test('utf8 vs dart:convert over the full code-point range', () {
      for (int i = 0; i < rounds; ++i) {
        var s = String.fromCharCodes(rndCodePoints(rng, rng.nextInt(33)));
        var ref = cvt.utf8.encode(s);
        expect(toUtf8(s), ref, reason: 'round=$i cps=${s.runes}');
        expect(fromUtf8(ref), s, reason: 'round=$i cps=${s.runes}');
      }
    });

    test('utf8 decoder agrees with dart:convert on random bytes', () {
      for (int i = 0; i < rounds; ++i) {
        var b = rndBytes(rng, rng.nextInt(17));
        String? ref;
        try {
          ref = cvt.utf8.decode(b); // allowMalformed: false
        } on FormatException {
          ref = null;
        }
        if (ref != null) {
          expect(fromUtf8(b), ref, reason: 'round=$i input=$b');
        } else {
          expect(
            () => fromUtf8(b),
            throwsFormatException,
            reason: 'round=$i input=$b',
          );
        }
      }
    });
  });
}
