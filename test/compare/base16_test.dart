// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

// Base-16 against outside references: other packages, dart:convert and
// dart:core, or the spec's own algorithm written out.

import 'package:convert/convert.dart' as cvtpkg;
import 'package:convertlib/convertlib.dart';
import 'package:hex/hex.dart' as hexpkg;
import 'package:test/test.dart';

import '../utils.dart';
import 'fuzz.dart';
import 'package:base_codecs/base_codecs.dart' as base_codecs;

void main() {
  group('Base-16 vs references, random inputs (seed=$seed)', () {
    final rng = seeded();

    test('hex vs toRadixString', () {
      for (int i = 0; i < rounds; ++i) {
        var b = rndBytes(rng, rng.nextInt(65));
        var expected = hexRef(b);
        expect(toHex(b), expected, reason: 'round=$i input=$b');
        expect(fromHex(expected), b, reason: 'round=$i');
      }
    });

    test('hex vs package:convert and package:hex', () {
      for (int i = 0; i < rounds; ++i) {
        var b = rndBytes(rng, rng.nextInt(65));
        var lower = cvtpkg.hex.encode(b);
        expect(toHex(b), lower, reason: 'round=$i input=$b');
        expect(toHex(b), hexpkg.HEX.encode(b), reason: 'round=$i input=$b');
        expect(toHex(b, upper: true), lower.toUpperCase(),
            reason: 'round=$i input=$b');
        var upper = toHex(b, upper: true);
        expect(fromHex(lower), cvtpkg.hex.decode(lower), reason: 'round=$i');
        expect(fromHex(upper), cvtpkg.hex.decode(upper), reason: 'round=$i');
        expect(fromHex(upper), hexpkg.HEX.decode(upper), reason: 'round=$i');
      }
    });
  });

  group('Base-16 vs base_codecs', () {
    test('encoding', () {
      for (int i = 0; i < 100; ++i) {
        var b = randomBytes(i);
        var hashlib = toHex(b, upper: true);
        var base = base_codecs.base16.encode(b);
        expect(base, hashlib, reason: 'length $i');
      }
    });
    test('decoding (lowercase)', () {
      for (int i = 0; i < 100; ++i) {
        var b = randomBytes(i);
        var h = toHex(b);
        var hashlib = fromHex(h);
        var base = base_codecs.base16.decode(h);
        expect(base, hashlib, reason: 'length $i');
      }
    });
    test('decoding (uppercase)', () {
      for (int i = 0; i < 100; ++i) {
        var b = randomBytes(i);
        var h = toHex(b, upper: true);
        var hashlib = fromHex(h);
        var base = base_codecs.base16.decode(h);
        expect(base, hashlib, reason: 'length $i');
      }
    });
  });
}
