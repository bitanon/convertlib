// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:convertlib/src/core/wipe.dart';
import 'package:test/test.dart';

/// A buffer of [n] bytes, every one 0xAA.
Uint8List _filled(int n) => Uint8List(n)..fillRange(0, n, 0xAA);

void main() {
  group('wipe zeroes', () {
    // around the 8-byte steps, the switch to a block at 56 bytes, and the
    // 4096-byte block
    for (final n in [0, 1, 7, 8, 9, 55, 56, 57, 64, 1000]) {
      test('a Uint8List of $n bytes', () {
        final data = _filled(n);
        wipe(data);
        expect(data, everyElement(0));
      });
    }
    for (final n in [4095, 4096, 4097, 8192, 10000]) {
      test('a Uint8List of $n bytes', () {
        final data = _filled(n);
        wipe(data);
        expect(data, everyElement(0));
      });
    }

    test('a Uint32List, every word', () {
      final data = Uint32List(17)..fillRange(0, 17, 0xFFFFFFFF);
      wipe(data);
      expect(data, everyElement(0));
    });

    test('a Uint16List, every half-word', () {
      final data = Uint16List(3000)..fillRange(0, 3000, 0xFFFF);
      wipe(data);
      expect(data, everyElement(0));
    });
  });

  group('wipe leaves the rest of the buffer', () {
    for (final length in [5, 57, 4100]) {
      for (int offset = 1; offset < 8; offset++) {
        test('a Uint8List view of $length bytes at offset $offset', () {
          final whole = _filled(length + 16);
          wipe(Uint8List.view(whole.buffer, offset, length));
          expect(whole.sublist(0, offset), everyElement(0xAA));
          expect(whole.sublist(offset, offset + length), everyElement(0));
          expect(whole.sublist(offset + length), everyElement(0xAA));
        });
      }
    }

    test('a Uint32List view of words 3 to 9', () {
      final whole = _filled(64);
      wipe(Uint32List.view(whole.buffer, 12, 7));
      expect(whole.sublist(0, 12), everyElement(0xAA));
      expect(whole.sublist(12, 40), everyElement(0));
      expect(whole.sublist(40), everyElement(0xAA));
    });
  });
}
