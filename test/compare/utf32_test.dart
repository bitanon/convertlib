// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

// UTF-32 against outside references: other packages, dart:convert and
// dart:core, or the spec's own algorithm written out.

import 'package:convertlib/convertlib.dart';
import 'package:test/test.dart';

import '../utils.dart';
import 'dart:math';

/// The octets of [text], built from `String.codeUnits` (UTF-16) or
/// `String.runes` (UTF-32), independent of the codec.
List<int> reference(String text, {bool le = false}) {
  const size = 32 ~/ 8;
  final units = size == 2 ? text.codeUnits : text.runes.toList();
  return [
    for (final u in units)
      for (int k = 0; k < size; k++) (u >> (8 * (le ? k : size - 1 - k))) & 0xFF
  ];
}

void main() {
  group('UTF-32 vs references, fixed inputs', () {
    test('encoding matches String.codeUnits / String.runes', () {
      final random = Random();
      for (int n = 0; n < 200; n++) {
        final text = String.fromCharCodes(randomCodePoints(random.nextInt(40)));
        expect(toUtf32(text), reference(text));
        expect(toUtf32(text, littleEndian: true), reference(text, le: true));
        expect(fromUtf32(reference(text)), text);
        expect(fromUtf32(reference(text, le: true), littleEndian: true), text);
      }
    });
  });
}
