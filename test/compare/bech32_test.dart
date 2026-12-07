// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

// Bech32 against outside references: other packages, dart:convert and
// dart:core, or the spec's own algorithm written out.

import 'dart:typed_data';

import 'package:convertlib/convertlib.dart';
import 'package:test/test.dart';

import '../utils.dart';
import 'fuzz.dart';

const _alphabet = 'qpzry9x8gf2tvdw0s3jn54khce6mua7l';

// BIP-173, "Checksum": the reference `bech32_polymod`, `bech32_hrp_expand`
// and `bech32_create_checksum`.
const _generators = [
  0x3b6a57b2,
  0x26508e6d,
  0x1ea119fa,
  0x3d4233dd,
  0x2a1462b3
];

int _refPolymod(List<int> values) {
  int chk = 1;
  for (final v in values) {
    final b = chk >> 25;
    chk = (chk & 0x1ffffff) << 5 ^ v;
    for (int i = 0; i < 5; i++) {
      if ((b >> i) & 1 == 1) chk ^= _generators[i];
    }
  }
  return chk;
}

String _refEncode(String hrp, List<int> words, int constant) {
  final expanded = [
    ...hrp.codeUnits.map((c) => c >> 5),
    0,
    ...hrp.codeUnits.map((c) => c & 31),
  ];
  final p = _refPolymod([...expanded, ...words, 0, 0, 0, 0, 0, 0]) ^ constant;
  final checksum = List.generate(6, (i) => (p >> (5 * (5 - i))) & 31);
  return '${hrp}1${[...words, ...checksum].map((w) => _alphabet[w]).join()}';
}

// BIP-173, `convertbits(data, 8, 5)`: regroups bytes into 5-bit words.
List<int> _refWords(List<int> bytes) {
  final out = <int>[];
  int acc = 0, bits = 0;
  for (final b in bytes) {
    acc = (acc << 8) | b;
    bits += 8;
    while (bits >= 5) {
      bits -= 5;
      out.add((acc >> bits) & 31);
    }
  }
  if (bits > 0) out.add((acc << (5 - bits)) & 31);
  return out;
}

void main() {
  group('Bech32 vs references, random inputs (seed=$seed)', () {
    final rng = seeded();

    // BIP-173, "Checksum": no package implements Bech32, so the reference
    // polymod itself, with its five conditional XORs.
    test('bech32 and bech32m vs the BIP-173 reference', () {
      const a = 'qpzry9x8gf2tvdw0s3jn54khce6mua7l';
      const g = [0x3b6a57b2, 0x26508e6d, 0x1ea119fa, 0x3d4233dd, 0x2a1462b3];
      String ref(String hrp, List<int> words, int constant) {
        int chk = 1;
        final values = [
          ...hrp.codeUnits.map((c) => c >> 5),
          0,
          ...hrp.codeUnits.map((c) => c & 31),
          ...words,
          0,
          0,
          0,
          0,
          0,
          0,
        ];
        for (final v in values) {
          final b = chk >> 25;
          chk = (chk & 0x1ffffff) << 5 ^ v;
          for (int i = 0; i < 5; i++) {
            if ((b >> i) & 1 == 1) chk ^= g[i];
          }
        }
        chk ^= constant;
        final sum = List.generate(6, (i) => (chk >> (5 * (5 - i))) & 31);
        return '${hrp}1${[...words, ...sum].map((w) => a[w]).join()}';
      }

      for (int i = 0; i < rounds; ++i) {
        final hrp = String.fromCharCodes(
                List.generate(1 + rng.nextInt(10), (_) => 33 + rng.nextInt(94)))
            .toLowerCase();
        final words = List.generate(rng.nextInt(60), (_) => rng.nextInt(32));
        final d = Bech32Data(hrp, words);
        final want = ref(hrp, words, 1), wantM = ref(hrp, words, 0x2bc830a3);
        expect(Bech32Codec.bech32.encoder.convert(d), want, reason: 'round=$i');
        expect(Bech32Codec.bech32m.encoder.convert(d), wantM,
            reason: 'round=$i');
        expect(Bech32Codec.bech32.decoder.convert(want).words, words);
        expect(Bech32Codec.bech32m.decoder.convert(wantM).words, words);
      }
    });
  });

  group('Bech32 vs references, fixed inputs', () {
    // About 25,000 checksum steps, each indexing the codec's polymod table
    // by 5 bits of state: all 32 entries are compared with the generators.
    test('every word vs the alphabet string', () {
      final s = Bech32Codec.bech32.encoder
          .convert(Bech32Data('a', List.generate(32, (i) => i)));
      expect(s.substring(2, 34), _alphabet);
    });
    test('random input vs the BIP-173 reference', () {
      for (int i = 0; i < 300; i++) {
        final b = randomBytes(i % 40);
        final hrp = String.fromCharCodes(
                randomNumbers(1 + i % 10, stop: 93).map((x) => 33 + x))
            .toLowerCase();
        final w = _refWords(b);
        expect(toBech32(hrp, b), _refEncode(hrp, w, 1), reason: '$hrp $b');
        expect(toBech32(hrp, b, m: true), _refEncode(hrp, w, 0x2bc830a3),
            reason: '$hrp $b');
        expect(fromBech32(_refEncode(hrp, w, 1)).bytes, b);
      }
    });
    test('Uint8List and List<int> data agree', () {
      final b = randomBytes(40);
      expect(toBech32('a', b), toBech32('a', b.toList()));
      expect(toBech32('a', Uint8List(0)), 'a12uel5l');
    });
  });
}
