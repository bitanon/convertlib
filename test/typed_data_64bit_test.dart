// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

// The 64-bit word lists exist only on the VM: on the web (dart2js has no
// Uint64List) this file does not compile.
@TestOn('vm')
library;

import 'dart:typed_data';

import 'package:convertlib/convertlib.dart';
import 'package:test/test.dart';

import 'typed_data_test.dart' show order, sameMemory, sample, viewOf;

void main() {
  group('64-bit words', () {
    test('every length and offset agrees with ByteData', () {
      final source = sample(32);
      for (var offset = 0; offset < 12; offset++) {
        for (var length = 0; length < 18; length++) {
          final bytes = Uint8List.sublistView(source, offset, offset + length);
          final data = ByteData.sublistView(Uint8List.fromList(bytes));
          for (final msbFirst in [false, true]) {
            final expected = [
              for (var i = 0; i + 8 <= length; i += 8)
                data.getUint64(i, order(msbFirst)),
            ];
            final reason = 'offset $offset, length $length, msb $msbFirst';
            final inputs = <Iterable<int>>[
              bytes,
              Int8List.view(source.buffer, offset, length),
              List.of(bytes),
              String.fromCharCodes(bytes).codeUnits,
              bytes.map((b) => b),
            ];
            for (final input in inputs) {
              final why = '$reason, ${input.runtimeType}';
              expect(toUint64List(input, msbFirst: msbFirst), expected,
                  reason: why);
              expect(asUint64List(input, msbFirst: msbFirst), expected,
                  reason: why);
            }
          }
        }
      }
    });

    test('elements are read as their low byte', () {
      final values = [0x101, -1, 0x2FE, 0x180, -128, 0x37F, 0x400, 0x1FF, 9];
      final data = ByteData.sublistView(Uint8List.fromList(values));
      for (final msbFirst in [false, true]) {
        expect(toUint64List(values, msbFirst: msbFirst),
            [data.getUint64(0, order(msbFirst))]);
      }
    });

    test('toUint64List always copies into its own buffer', () {
      final source = sample(24);
      for (final msbFirst in [false, true]) {
        final words = toUint64List(Uint8List.sublistView(source, 8, 25 - 1),
            msbFirst: msbFirst);
        expect(sameMemory(words, source), isFalse);
        expect(words.offsetInBytes, 0);
        expect(words.buffer.lengthInBytes, 8 * words.length);
      }
    });

    test('asUint64List views aligned 8-bit lists, little-endian only', () {
      final source = sample(32);
      final words = asUint64List(Uint8List.sublistView(source, 8, 27));
      expect(sameMemory(words, source), isTrue);
      expect(words.offsetInBytes, 8);
      expect(words.length, 2);
      final signed = asUint64List(Int8List.view(source.buffer, 16, 16));
      expect(signed.offsetInBytes, 16);
      expect(sameMemory(signed, source), isTrue);
      for (final copied in [
        asUint64List(Uint8List.sublistView(source, 4, 20)),
        asUint64List(source, msbFirst: true),
        asUint64List(List.of(source)),
      ]) {
        expect(sameMemory(copied, source), isFalse);
        expect(copied.offsetInBytes, 0);
      }
    });

    test(
        'asUint64List gives the same words as toUint64List for every typed list',
        () {
      final List<int> values = [
        0x0102, 0x0304, 0x0506, 0x0708, 0x090A, 0x0B0C, 0x0D0E, 0x0F10, //
        0x1112, 0x1314, 0x1516, 0x1718, 0x191A, 0x1B1C, 0x1D1E, 0x1F20,
        0x2122, 0x2324, 0x2526, 0x2728,
      ];
      final lists = <List<int>>[
        Uint16List.fromList(values),
        Int16List.fromList(values),
        Uint32List.fromList(values),
        Int32List.fromList(values),
        Uint64List.fromList(values),
        Int64List.fromList(values),
      ];
      for (final list in lists) {
        for (var start = 0; start < 4; start++) {
          final view = viewOf(list as TypedData, start, start + 16);
          for (final msbFirst in [false, true]) {
            final bytes = ByteData.sublistView(Uint8List.fromList(view));
            final expected = [
              for (var i = 0; i + 8 <= bytes.lengthInBytes; i += 8)
                bytes.getUint64(i, order(msbFirst)),
            ];
            final reason =
                '${list.runtimeType} from $start, msbFirst $msbFirst';
            expect(toUint64List(view, msbFirst: msbFirst), expected,
                reason: reason);
            expect(asUint64List(view, msbFirst: msbFirst), expected,
                reason: reason);
          }
        }
      }
    });

    test('fromUint64Words', () {
      final bytes = sample(16);
      final words = Uint64List.view(Uint8List.fromList(bytes).buffer);
      final little = fromUint64Words(words);
      expect(little, bytes);
      expect(sameMemory(little, words), isTrue);
      final big = fromUint64Words(words, msbFirst: true);
      expect(
          big, [...bytes.sublist(0, 8).reversed, ...bytes.sublist(8).reversed]);
      expect(
          fromUint64Words(Uint64List.sublistView(words, 1)), bytes.sublist(8));
      expect(fromUint64Words(Uint64List(0)), isEmpty);
    });

    test('round trips in both orders', () {
      final bytes = sample(40);
      for (final msbFirst in [false, true]) {
        final words = toUint64List(bytes, msbFirst: msbFirst);
        expect(fromUint64Words(words, msbFirst: msbFirst), bytes);
      }
    });
  });
}
