// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

// NFC against another package: unorm_dart.

import 'dart:math';

import 'package:convertlib/convertlib.dart';
import 'package:test/test.dart';
import 'package:unorm_dart/unorm_dart.dart' as unorm;

import '../fixtures/nfc_vectors.dart';
import 'fuzz.dart';

/// Every character that the test of Unicode names, so nearly every one that
/// normalization does something with.
final _named = {
  for (final part in [nfcPart0, nfcPart1, nfcPart2, nfcPart3, nfcPart4])
    for (final x in part.split(RegExp(r'[^0-9A-F]+')))
      if (x.isNotEmpty) int.parse(x, radix: 16),
}.toList()
  ..sort();

/// Random text of [n] characters. Half of the time it stays close to one place
/// in the list, so that characters of one script meet.
List<int> _text(Random rng, int n) {
  final near = rng.nextBool() ? rng.nextInt(_named.length) : -1;
  return List.generate(n, (_) {
    switch (rng.nextInt(10)) {
      case 0:
        return 0x61 + rng.nextInt(26);
      case 1:
        return 0x300 + rng.nextInt(0x70);
      case 2:
        return 0x1100 + rng.nextInt(0x100);
      case 3:
        return 0xAC00 + rng.nextInt(11172);
      case 4:
        return rndCodePoints(rng, 1).first;
      default:
        return near < 0
            ? _named[rng.nextInt(_named.length)]
            : _named[(near + rng.nextInt(40)) % _named.length];
    }
  });
}

void main() {
  test('NFC vs unorm_dart, random text', () {
    final rng = seeded();
    for (int i = 0; i < rounds; i++) {
      final points = _text(rng, rng.nextInt(40));
      final text = String.fromCharCodes(points);
      expect(toNfc(text), unorm.nfc(text),
          reason: 'round=$i input=${points.map((x) => x.toRadixString(16))}');
    }
  });

  test('NFC vs unorm_dart, from the decomposed form', () {
    final rng = seeded();
    for (int i = 0; i < rounds; i++) {
      final text = unorm.nfd(String.fromCharCodes(_text(rng, 20)));
      expect(toNfc(text), unorm.nfc(text),
          reason:
              'round=$i input=${text.runes.map((x) => x.toRadixString(16))}');
    }
  });
}
