// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

// Base-32 against outside references: other packages, dart:convert and
// dart:core, or the spec's own algorithm written out.

import 'dart:typed_data';

import 'package:base32/base32.dart' as b32pkg;
import 'package:base_codecs/base_codecs.dart' as bc;
import 'package:convertlib/convertlib.dart';
import 'package:test/test.dart';

import '../utils.dart';
import 'fuzz.dart';
import 'package:base32/base32.dart' as base32;
import 'package:base32/encodings.dart';
import 'package:base_codecs/base_codecs.dart' as base_codecs;

void main() {
  group('Base-32 vs references, random inputs (seed=$seed)', () {
    final rng = seeded();

    test('base32 vs base_codecs and package:base32', () {
      for (int i = 0; i < rounds; ++i) {
        var b = rndBytes(rng, rng.nextInt(65));
        expect(toBase32(b), bc.base32RfcEncode(b), reason: 'round=$i input=$b');
        expect(toBase32(b), b32pkg.base32.encode(Uint8List.fromList(b)),
            reason: 'round=$i input=$b');
        expect(fromBase32(bc.base32RfcEncode(b)), b, reason: 'round=$i');
      }
    });

    test('base32hex vs base_codecs', () {
      for (int i = 0; i < rounds; ++i) {
        var b = rndBytes(rng, rng.nextInt(65));
        expect(toBase32(b, codec: Base32Codec.hex), bc.base32RfcHexEncode(b),
            reason: 'round=$i input=$b');
      }
    });

    test('crockford vs base_codecs', () {
      for (int i = 0; i < rounds; ++i) {
        var b = rndBytes(rng, rng.nextInt(65));
        expect(toBase32(b, codec: Base32Codec.crockford),
            bc.base32CrockfordEncode(b),
            reason: 'round=$i input=$b');
      }
    });
  });

  group('Base-32 vs base_codecs', () {
    test('encoding', () {
      for (int i = 0; i < 100; ++i) {
        var b = randomBytes(i);
        var hashlib = toBase32(b);
        var other = base_codecs.base32RfcEncode(b);
        expect(hashlib, other, reason: 'length $i');
      }
    });
    test('decoding (uppercase)', () {
      for (int i = 0; i < 100; ++i) {
        var b = randomBytes(i);
        var h = toBase32(b);
        var hashlib = fromBase32(h);
        var other = base_codecs.base32RfcDecode(h);
        expect(hashlib, other, reason: 'length $i');
      }
    });
    test('decoding (lowercase)', () {
      for (int i = 0; i < 100; ++i) {
        var b = randomBytes(i);
        var h = toBase32(b, lower: true);
        var hashlib = fromBase32(h);
        var other = base_codecs.base32RfcDecode(h);
        expect(hashlib, other, reason: 'length $i');
      }
    });
  });

  // Crockford decoding is case-insensitive and, per the specification,
  // substitutes the ambiguous letters (I/i/L/l -> 1 and O/o -> 0); U/u is not
  // part of the alphabet. The external oracle is `package:base_codecs`'
  // `base32Crockford`, which applies the same rules.
  // https://www.crockford.com/base32.html
  group('Base-32 Crockford decoding vs base_codecs (spec-compliant)', () {
    test('encoding matches base_codecs', () {
      for (int i = 0; i < 100; ++i) {
        var b = randomBytes(i);
        var ours = toBase32(b, codec: Base32Codec.crockford);
        expect(ours, base_codecs.base32CrockfordEncode(b), reason: '$i');
      }
    });
    test('decoding uppercase matches base_codecs', () {
      for (int i = 0; i < 100; ++i) {
        var b = randomBytes(i);
        var s = toBase32(b, codec: Base32Codec.crockford);
        expect(fromBase32(s, codec: Base32Codec.crockford),
            base_codecs.base32CrockfordDecode(s),
            reason: '$i');
      }
    });
    test('decoding lowercase matches base_codecs', () {
      for (int i = 0; i < 100; ++i) {
        var b = randomBytes(i);
        var s = toBase32(b, codec: Base32Codec.crockford).toLowerCase();
        expect(fromBase32(s, codec: Base32Codec.crockford),
            base_codecs.base32CrockfordDecode(s),
            reason: '$i');
      }
    });
    test('ambiguous letters I/i/L/l -> 1 and O/o -> 0', () {
      // "foo" encodes to "CSQPY"; lowercase must decode identically.
      expect(fromBase32('csqpy', codec: Base32Codec.crockford),
          equals('foo'.codeUnits));
      // Every spelling of the ambiguous symbols matches the reference.
      for (final s in ['10', '1O', 'IO', 'io', 'i0', 'L0', 'lo']) {
        expect(fromBase32(s, codec: Base32Codec.crockford),
            base_codecs.base32CrockfordDecode(s),
            reason: s);
      }
    });
    test('U and u are rejected', () {
      expect(
          () => fromBase32('U0', codec: Base32Codec.crockford),
          throwsWith<FormatException>(
              'FormatException: Invalid character 85 at 0'));
      expect(
          () => fromBase32('u0', codec: Base32Codec.crockford),
          throwsWith<FormatException>(
              'FormatException: Invalid character 117 at 0'));
    });
  });

  group('Base-32 vs package:base32', () {
    test('encoding (uppercase)', () {
      for (int i = 0; i < 100; ++i) {
        var b = randomBytes(i);
        var hashlib = toBase32(b);
        var other = base32.base32.encodeString(String.fromCharCodes(b));
        expect(hashlib, other, reason: 'length $i');
      }
    });
    test('encoding (lowercase)', () {
      for (int i = 0; i < 100; ++i) {
        var b = randomBytes(i);
        var hashlib = toBase32(b, lower: true);
        var other = base32.base32.encodeString(String.fromCharCodes(b),
            encoding: Encoding.nonStandardRFC4648Lower);
        expect(hashlib, other, reason: 'length $i');
      }
    });
    test('decoding (uppercase)', () {
      for (int i = 0; i < 100; ++i) {
        var b = randomBytes(i);
        var h = toBase32(b);
        var hashlib = fromBase32(h);
        var other = base32.base32.decode(h);
        expect(hashlib, other, reason: 'length $i');
      }
    });
    test('decoding (lowercase)', () {
      for (int i = 0; i < 100; ++i) {
        var b = randomBytes(i);
        var h = toBase32(b, lower: true);
        var hashlib = fromBase32(h);
        var other = base32.base32.decode(
          h,
          encoding: Encoding.nonStandardRFC4648Lower,
        );
        expect(hashlib, other, reason: 'length $i');
      }
    });
  });
}
