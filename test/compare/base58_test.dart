// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

// Base-58 against outside references: other packages, dart:convert and
// dart:core, or the spec's own algorithm written out.

import 'dart:typed_data';

import 'package:base_codecs/base_codecs.dart' as bc;
import 'package:convertlib/convertlib.dart';
import 'package:test/test.dart';

import '../utils.dart';
import 'fuzz.dart';
import 'package:base_codecs/base_codecs.dart' as base_codecs;

void main() {
  group('Base-58 vs references, random inputs (seed=$seed)', () {
    final rng = seeded();

    test('base58 vs base_codecs', () {
      for (int i = 0; i < rounds; ++i) {
        var b = rndBytes(rng, rng.nextInt(65));
        // Leading zero bytes encode as leading first characters.
        if (i.isEven) b.fillRange(0, rng.nextInt(b.length + 1), 0);
        for (final c in [
          [Base58Codec.standard, bc.base58BitcoinEncode],
          [Base58Codec.flickr, bc.base58FlickrEncode],
          [Base58Codec.ripple, bc.base58RippleEncode],
        ]) {
          var codec = c[0] as Base58Codec;
          var expected = (c[1] as String Function(Uint8List))(b);
          expect(toBase58(b, codec: codec), expected,
              reason: 'round=$i input=$b');
          expect(fromBase58(expected, codec: codec), b, reason: 'round=$i');
        }
      }
    });
  });

  // The reference is base_codecs' encoder. Decoding is checked against the
  // original bytes, not base_codecs' decoder, which fails to roundtrip about
  // 1 in 300 of its own outputs (base_codecs 1.0.1): it decodes
  // `kMN5eDXMAhCV` (Ripple) to `[1, 183, ...]` instead of `[58, 183, ...]`.
  group('Base-58 vs references, fixed inputs', () {
    test('standard vs base_codecs', () {
      for (int i = 0; i < 100; ++i) {
        final b = randomBytes(i);
        if (i % 7 == 0 && i > 0) b.fillRange(0, i ~/ 7, 0);
        final r = base_codecs.base58BitcoinEncode(b);
        expect(toBase58(b), r, reason: '$b');
        expect(fromBase58(r), b, reason: r);
      }
    });
    test('flickr vs base_codecs', () {
      for (int i = 0; i < 100; ++i) {
        final b = randomBytes(i);
        final r = base_codecs.base58FlickrEncode(b);
        expect(toBase58(b, codec: Base58Codec.flickr), r, reason: '$b');
        expect(fromBase58(r, codec: Base58Codec.flickr), b, reason: r);
      }
    });
    test('ripple vs base_codecs', () {
      for (int i = 0; i < 100; ++i) {
        final b = randomBytes(i);
        final r = base_codecs.base58RippleEncode(b);
        expect(toBase58(b, codec: Base58Codec.ripple), r, reason: '$b');
        expect(fromBase58(r, codec: Base58Codec.ripple), b, reason: r);
      }
    });
    // Inputs whose base_codecs encoding its own decoder gets wrong. The
    // encodings are from base_codecs, the bytes are the original inputs.
    test('inputs base_codecs fails to roundtrip', () {
      final b1 = [58, 183, 163, 83, 186, 215, 51, 181, 20];
      expect(toBase58(b1, codec: Base58Codec.ripple), 'kMN5eDXMAhCV');
      expect(fromBase58('kMN5eDXMAhCV', codec: Base58Codec.ripple), b1);
      final b2 = [116, 199, 230];
      expect(toBase58(b2, codec: Base58Codec.ripple), 'gNnK');
      expect(fromBase58('gNnK', codec: Base58Codec.ripple), b2);
    });
    test('long input vs base_codecs', () {
      final b = Uint8List.fromList(randomBytes(1000));
      final r = base_codecs.base58BitcoinEncode(b);
      expect(toBase58(b), r);
      expect(fromBase58(r), b);
    });
  });
}
