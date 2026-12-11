// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:convertlib/convertlib.dart';
import 'package:convertlib/src/codecs/typed_data/number.dart' as web;
import 'package:test/test.dart';

import 'utils.dart';

/// [length] bytes with distinct values, all different from their neighbors.
Uint8List sample(int length) =>
    Uint8List.fromList(List.generate(length, (i) => (i * 167 + 13) & 0xFF));

Endian order(bool msbFirst) => msbFirst ? Endian.big : Endian.little;

/// True on dart2js, where an `int` is a double.
const bool isWeb = identical(0, 0.0);

/// A view of elements [start] to [end] of [list], of the same type: on the
/// same memory, at the byte offset of element [start].
List<int> viewOf(TypedData list, int start, int end) => switch (list) {
      Uint16List l => Uint16List.sublistView(l, start, end),
      Int16List l => Int16List.sublistView(l, start, end),
      Uint32List l => Uint32List.sublistView(l, start, end),
      Int32List l => Int32List.sublistView(l, start, end),
      Uint64List l => Uint64List.sublistView(l, start, end),
      Int64List l => Int64List.sublistView(l, start, end),
      _ => throw ArgumentError(list.runtimeType),
    };

/// Whether [a] and [b] live in the same memory: a byte written through one
/// buffer is read back through the other.
bool sameMemory(TypedData a, TypedData b) {
  final x = Uint8List.view(a.buffer);
  final y = Uint8List.view(b.buffer);
  if (x.isEmpty || x.length != y.length) return false;
  final old = x[0];
  x[0] = old ^ 1;
  final shared = y[0] == x[0];
  x[0] = old;
  return shared;
}

void main() {
  group('asUint8List', () {
    test('a Uint8List is returned as is', () {
      final whole = sample(8);
      final part = Uint8List.sublistView(whole, 2, 6);
      expect(asUint8List(whole), same(whole));
      expect(asUint8List(part), same(part));
    });

    test('8-bit typed lists are a view of their bytes', () {
      final signed = Int8List.fromList([1, -1, -128, 127, 5]);
      final clamped = Uint8ClampedList.fromList([0, 300, 7, 255]);
      for (final List<int> list in [signed, clamped]) {
        final result = asUint8List(list);
        expect(result, Uint8List.fromList(list));
        expect(sameMemory(result, list as TypedData), isTrue);
      }
      final part = Int8List.sublistView(signed, 1, 3);
      final view = asUint8List(part);
      expect(view, [0xFF, 0x80]);
      expect(view.offsetInBytes, 1);
      view[0] = 0x11;
      expect(signed[1], 0x11);
    });

    test('other input is copied, keeping the low byte of each element', () {
      final List<List<int>> lists = [
        [1, 0x100, -1, 0x1FF, -128],
        'AéĀ'.codeUnits,
        Uint16List.fromList([0x0102, 0xFEFF, 0x0304]),
        Int32List.fromList([-2, 0x7F]),
      ];
      for (final list in lists) {
        expect(asUint8List(list), Uint8List.fromList(list), reason: '$list');
      }
      final words = Uint16List.fromList([0x0102]);
      expect(sameMemory(asUint8List(words), words), isFalse);
      expect(asUint8List(Iterable.generate(3, (i) => 254 + i)), [254, 255, 0]);
      expect(asUint8List(<int>[]), isEmpty);
    });

    test('with clip: false, bytes in 0..255 give the same result', () {
      final whole = sample(8);
      expect(asUint8List(whole, clip: false), same(whole));
      final clamped = Uint8ClampedList.fromList([0, 7, 255]);
      final view = asUint8List(clamped, clip: false);
      expect(view, [0, 7, 255]);
      expect(sameMemory(view, clamped), isTrue);
      final List<List<int>> lists = [
        [0, 1, 0x7F, 0x80, 0xFF],
        'Aé'.codeUnits,
        Int8List.fromList([0, 5, 127]),
        Uint16List.fromList([0, 0xFF]),
      ];
      for (final list in lists) {
        final result = asUint8List(list, clip: false);
        expect(result, Uint8List.fromList(list), reason: '$list');
        expect(sameMemory(result, whole), isFalse);
      }
      final signed = Int8List.fromList([1, 2]);
      expect(sameMemory(asUint8List(signed, clip: false), signed), isFalse);
      expect(asUint8List(Iterable.generate(3, (i) => 253 + i), clip: false),
          [253, 254, 255]);
      expect(asUint8List(<int>[], clip: false), isEmpty);
    });

    test('with clip: false, an element outside 0..255 throws', () {
      final cases = <Iterable<int>, String>{
        [1, 2, 0x100]: 'Invalid byte 256 at 2',
        [-1]: 'Invalid byte -1 at 0',
        Int8List.fromList([3, -128]): 'Invalid byte -128 at 1',
        Uint16List.fromList([0x1FF]): 'Invalid byte 511 at 0',
        'AĀ'.codeUnits: 'Invalid byte 256 at 1',
        Iterable.generate(2, (i) => 255 + i): 'Invalid byte 256 at 1',
      };
      cases.forEach((input, message) {
        expect(
          () => asUint8List(input, clip: false),
          throwsWith<FormatException>('FormatException: $message'),
          reason: '$input',
        );
      });
    });
  });

  group('toUint8List', () {
    test('a Uint8List is copied into its own buffer', () {
      final whole = sample(8);
      final part = Uint8List.sublistView(whole, 2, 6);
      for (final bytes in [whole, part]) {
        final result = toUint8List(bytes);
        expect(result, bytes);
        expect(result, isNot(same(bytes)));
        expect(result.offsetInBytes, 0);
        expect(result.buffer.lengthInBytes, bytes.length);
        result[0] ^= 0xFF;
        expect(bytes[0], isNot(result[0]));
      }
    });

    test('typed lists keep the low byte of each element', () {
      final List<List<int>> lists = [
        Int8List.fromList([1, -1, -128, 127, 5]),
        Uint8ClampedList.fromList([0, 300, 7, 255]),
        Uint16List.fromList([0x0102, 0xFEFF, 0x0304]),
        Int16List.fromList([-1, 0x1234, -0x8000]),
        Uint32List.fromList([0x01020304, 0xFFFFFFFF]),
        Int32List.fromList([-2, 0x7F]),
      ];
      for (final list in lists) {
        final result = toUint8List(list);
        expect(result, Uint8List.fromList(list), reason: '$list');
        expect(sameMemory(result, list as TypedData), isFalse);
      }
    });

    test('lists keep the low byte of each element', () {
      const expected = [1, 0, 0xFF, 0xFF, 0x80];
      final values = [1, 0x100, -1, 0x1FF, -128];
      expect(toUint8List(values), expected);
      expect(toUint8List(List.of(values, growable: false)), expected);
      expect(toUint8List('AéĀ'.codeUnits), [0x41, 0xE9, 0x00]);
    });

    test('other iterables are copied', () {
      expect(toUint8List(Iterable.generate(3, (i) => 254 + i)), [254, 255, 0]);
      expect(toUint8List({7, 8}), [7, 8]);
    });

    test('empty input', () {
      expect(toUint8List(<int>[]), isEmpty);
      expect(toUint8List(Uint8List(0)), isEmpty);
    });
  });

  group('32-bit words', () {
    test('known answers', () {
      final bytes = [1, 2, 3, 4, 5, 6, 7, 8, 9];
      expect(toUint32List(bytes), [0x04030201, 0x08070605]);
      expect(toUint32List(bytes, msbFirst: true), [0x01020304, 0x05060708]);
      expect(toUint32List([0x101, 0x1FF, -2, 0x80]), [0x80FEFF01]);
      expect(
          toUint32List([0x101, 0x1FF, -2, 0x80], msbFirst: true), [0x01FFFE80]);
    });

    test('every length and offset agrees with ByteData', () {
      final source = sample(24);
      for (var offset = 0; offset < 8; offset++) {
        for (var length = 0; length < 10; length++) {
          final bytes = Uint8List.sublistView(source, offset, offset + length);
          final copy = Uint8List.fromList(bytes);
          final data = ByteData.sublistView(copy);
          for (final msbFirst in [false, true]) {
            final expected = [
              for (var i = 0; i + 4 <= length; i += 4)
                data.getUint32(i, order(msbFirst)),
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
              expect(toUint32List(input, msbFirst: msbFirst), expected,
                  reason: why);
              expect(asUint32List(input, msbFirst: msbFirst), expected,
                  reason: why);
            }
          }
        }
      }
    });

    test('toUint32List always copies into its own buffer', () {
      final source = sample(16);
      for (final msbFirst in [false, true]) {
        final words = toUint32List(Uint8List.sublistView(source, 4, 13),
            msbFirst: msbFirst);
        expect(sameMemory(words, source), isFalse);
        expect(words.offsetInBytes, 0);
        expect(words.buffer.lengthInBytes, 8);
      }
    });

    test('asUint32List views aligned 8-bit lists, little-endian only', () {
      final source = sample(16);
      final words = asUint32List(Uint8List.sublistView(source, 4, 13));
      expect(sameMemory(words, source), isTrue);
      expect(words.offsetInBytes, 4);
      expect(words.length, 2);
      final signed = asUint32List(Int8List.view(source.buffer, 8, 8));
      expect(signed.offsetInBytes, 8);
      expect(sameMemory(signed, source), isTrue);
      for (final copied in [
        asUint32List(Uint8List.sublistView(source, 1, 9)),
        asUint32List(source, msbFirst: true),
        asUint32List(List.of(source)),
      ]) {
        expect(sameMemory(copied, source), isFalse);
        expect(copied.offsetInBytes, 0);
      }
    });

    test(
        'asUint32List gives the same words as toUint32List for every typed list',
        () {
      // Each element is read as its low byte (Uint8List.fromList), whatever
      // its size, offset or the byte order, then grouped 4 bytes a word.
      final List<int> values = [
        0x0102, 0x0304, 0x0506, 0x0708, 0x090A, 0x0B0C, 0x0D0E, 0x0F10, //
        0x1112, 0x1314, 0x1516, 0x1718, 0x191A, 0x1B1C, 0x1D1E, 0x1F20,
      ];
      final lists = <List<int>>[
        Uint16List.fromList(values),
        Int16List.fromList(values),
        Uint32List.fromList(values),
        Int32List.fromList(values),
        // dart2js has no 64-bit typed lists.
        if (!isWeb) Uint64List.fromList(values),
        if (!isWeb) Int64List.fromList(values),
      ];
      for (final list in lists) {
        final typed = list as TypedData;
        // Every offset of a view on the same memory, aligned or not.
        for (var start = 0; start < 4; start++) {
          final view = viewOf(typed, start, start + 8);
          for (final msbFirst in [false, true]) {
            final bytes = ByteData.sublistView(Uint8List.fromList(view));
            final expected = [
              for (var i = 0; i + 4 <= bytes.lengthInBytes; i += 4)
                bytes.getUint32(i, order(msbFirst)),
            ];
            final reason =
                '${list.runtimeType} from $start, msbFirst $msbFirst';
            expect(toUint32List(view, msbFirst: msbFirst), expected,
                reason: reason);
            expect(asUint32List(view, msbFirst: msbFirst), expected,
                reason: reason);
          }
        }
      }
    });

    test('fromUint32Words', () {
      final words = Uint32List.fromList([0x01020304, 0xA0B0C0D0]);
      final little = fromUint32Words(words);
      expect(little, [4, 3, 2, 1, 0xD0, 0xC0, 0xB0, 0xA0]);
      expect(sameMemory(little, words), isTrue);
      expect(fromUint32Words(words, msbFirst: true),
          [1, 2, 3, 4, 0xA0, 0xB0, 0xC0, 0xD0]);
      final part = Uint32List.sublistView(words, 1);
      expect(fromUint32Words(part), [0xD0, 0xC0, 0xB0, 0xA0]);
      expect(fromUint32Words(Uint32List(0)), isEmpty);
    });

    test('round trips in both orders', () {
      final bytes = sample(20);
      for (final msbFirst in [false, true]) {
        final words = toUint32List(bytes, msbFirst: msbFirst);
        expect(fromUint32Words(words, msbFirst: msbFirst), bytes);
      }
    });
  });

  group('16-bit words', () {
    test('known answers', () {
      final bytes = [1, 2, 3, 4, 5];
      expect(toUint16List(bytes), [0x0201, 0x0403]);
      expect(toUint16List(bytes, msbFirst: true), [0x0102, 0x0304]);
      expect(toUint16List([0x1FF, -2]), [0xFEFF]);
      expect(toUint16List([0x1FF, -2], msbFirst: true), [0xFFFE]);
    });

    test('every length and offset agrees with ByteData', () {
      final source = sample(16);
      for (var offset = 0; offset < 4; offset++) {
        for (var length = 0; length < 8; length++) {
          final bytes = Uint8List.sublistView(source, offset, offset + length);
          final copy = Uint8List.fromList(bytes);
          final data = ByteData.sublistView(copy);
          for (final msbFirst in [false, true]) {
            final expected = [
              for (var i = 0; i + 2 <= length; i += 2)
                data.getUint16(i, order(msbFirst)),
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
              expect(toUint16List(input, msbFirst: msbFirst), expected,
                  reason: why);
              expect(asUint16List(input, msbFirst: msbFirst), expected,
                  reason: why);
            }
          }
        }
      }
    });

    test('toUint16List always copies into its own buffer', () {
      final source = sample(8);
      for (final msbFirst in [false, true]) {
        final words = toUint16List(Uint8List.sublistView(source, 2, 7),
            msbFirst: msbFirst);
        expect(sameMemory(words, source), isFalse);
        expect(words.offsetInBytes, 0);
        expect(words.buffer.lengthInBytes, 4);
      }
    });

    test('asUint16List views aligned 8-bit lists, little-endian only', () {
      final source = sample(8);
      final words = asUint16List(Uint8List.sublistView(source, 2, 7));
      expect(sameMemory(words, source), isTrue);
      expect(words.offsetInBytes, 2);
      expect(words.length, 2);
      final clamped = asUint16List(Uint8ClampedList.view(source.buffer, 4, 4));
      expect(clamped.offsetInBytes, 4);
      expect(sameMemory(clamped, source), isTrue);
      for (final copied in [
        asUint16List(Uint8List.sublistView(source, 1, 5)),
        asUint16List(source, msbFirst: true),
        asUint16List(List.of(source)),
      ]) {
        expect(sameMemory(copied, source), isFalse);
        expect(copied.offsetInBytes, 0);
      }
    });

    test(
        'asUint16List gives the same words as toUint16List for every typed list',
        () {
      // Each element is read as its low byte (Uint8List.fromList), whatever
      // its size, offset or the byte order, then grouped 2 bytes a word.
      final List<int> values = [
        0x0102, 0x0304, 0x0506, 0x0708, 0x090A, 0x0B0C, 0x0D0E, 0x0F10, //
        0x1112, 0x1314, 0x1516, 0x1718, 0x191A, 0x1B1C, 0x1D1E, 0x1F20,
      ];
      final lists = <List<int>>[
        Uint16List.fromList(values),
        Int16List.fromList(values),
        Uint32List.fromList(values),
        Int32List.fromList(values),
        // dart2js has no 64-bit typed lists.
        if (!isWeb) Uint64List.fromList(values),
        if (!isWeb) Int64List.fromList(values),
      ];
      for (final list in lists) {
        final typed = list as TypedData;
        // Every offset of a view on the same memory, aligned or not.
        for (var start = 0; start < 4; start++) {
          final view = viewOf(typed, start, start + 4);
          for (final msbFirst in [false, true]) {
            final bytes = ByteData.sublistView(Uint8List.fromList(view));
            final expected = [
              for (var i = 0; i + 2 <= bytes.lengthInBytes; i += 2)
                bytes.getUint16(i, order(msbFirst)),
            ];
            final reason =
                '${list.runtimeType} from $start, msbFirst $msbFirst';
            expect(toUint16List(view, msbFirst: msbFirst), expected,
                reason: reason);
            expect(asUint16List(view, msbFirst: msbFirst), expected,
                reason: reason);
          }
        }
      }
    });

    test('fromUint16Words', () {
      final words = Uint16List.fromList([0x0102, 0xA0B0]);
      final little = fromUint16Words(words);
      expect(little, [2, 1, 0xB0, 0xA0]);
      expect(sameMemory(little, words), isTrue);
      expect(fromUint16Words(words, msbFirst: true), [1, 2, 0xA0, 0xB0]);
      expect(fromUint16Words(Uint16List.sublistView(words, 1)), [0xB0, 0xA0]);
    });

    test('round trips in both orders', () {
      final bytes = sample(10);
      for (final msbFirst in [false, true]) {
        final words = toUint16List(bytes, msbFirst: msbFirst);
        expect(fromUint16Words(words, msbFirst: msbFirst), bytes);
      }
    });
  });

  group('fromNumber and toNumber', () {
    test('known answers', () {
      expect(fromNumber(0x0102, 2), [2, 1]);
      expect(fromNumber(0x0102, 2, msbFirst: true), [1, 2]);
      expect(fromNumber(0x010203, 4), [3, 2, 1, 0]);
      expect(fromNumber(0x010203, 4, msbFirst: true), [0, 1, 2, 3]);
      // An 8-byte big-endian counter, as HOTP uses (RFC 4226).
      expect(fromNumber(1, 8, msbFirst: true), [0, 0, 0, 0, 0, 0, 0, 1]);
      expect(fromNumber(0x0010203040506, 7),
          [0x06, 0x05, 0x04, 0x03, 0x02, 0x01, 0x00]);
      expect(toNumber([2, 1]), 0x0102);
      expect(toNumber([1, 2], msbFirst: true), 0x0102);
      expect(toNumber([0x106, 0x105, -4]), 0xFC0506);
      expect(toNumber([0, 0, 0, 0, 0, 0, 0, 1], msbFirst: true), 1);
    });

    test('every length agrees with ByteData and round trips', () {
      for (var length = 1; length <= 7; length++) {
        // The largest value that fits, capped at 2^53 - 1 for the web.
        var max = 1;
        for (var i = 0; i < length; i++) {
          max *= 256;
        }
        max = length >= 7 ? 0x1FFFFFFFFFFFFF : max - 1;
        for (final value in [0, 1, 0x5A, max ~/ 3, max]) {
          final expected = Uint8List(8);
          final data = ByteData.sublistView(expected);
          data.setUint32(0, value % 4294967296, Endian.little);
          data.setUint32(4, value ~/ 4294967296, Endian.little);
          final little = expected.sublist(0, length);
          expect(fromNumber(value, length), little, reason: '$value/$length');
          expect(fromNumber(value, length, msbFirst: true),
              little.reversed.toList());
          expect(toNumber(little), value);
          expect(toNumber(little.reversed.toList(), msbFirst: true), value);
        }
      }
    });

    test('a value that does not fit is rejected', () {
      expect(
          () => fromNumber(256, 1),
          throwsWith<ArgumentError>(
              'Invalid argument (value): does not fit in 1 bytes: 256'));
      expect(
          () => fromNumber(0x10000, 2),
          throwsWith<ArgumentError>(
              'Invalid argument (value): does not fit in 2 bytes: 65536'));
      expect(
          () => fromNumber(0x100000000, 4),
          throwsWith<ArgumentError>(
              'Invalid argument (value): does not fit in 4 bytes: 4294967296'));
      expect(
          () => fromNumber(0x10000000000, 5),
          throwsWith<ArgumentError>(
              'Invalid argument (value): does not fit in 5 bytes: 1099511627776'));
      expect(
          () => fromNumber(-1, 1),
          throwsWith<ArgumentError>(
              'Invalid argument (value): does not fit in 1 bytes: -1'));
      expect(
          () => fromNumber(-1, 7),
          throwsWith<ArgumentError>(
              'Invalid argument (value): does not fit in 7 bytes: -1'));
    });

    test('truncate keeps the low bytes', () {
      expect(fromNumber(0x1234, 1, truncate: true), [0x34]);
      expect(fromNumber(-1, 2, truncate: true), [0xFF, 0xFF]);
      expect(fromNumber(0x123456789, 4, truncate: true, msbFirst: true),
          [0x23, 0x45, 0x67, 0x89]);
    });

    test('eight bytes hold any int as its two\'s complement', () {
      expect(fromNumber(-1, 8), List.filled(8, 0xFF));
      expect(fromNumber(-2, 8, msbFirst: true),
          [0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFE]);
    });

    test('a bad length is rejected', () {
      expect(
          () => fromNumber(1, 0),
          throwsWith<ArgumentError>(
              'Invalid argument (length): must be 1 to 8: 0'));
      expect(
          () => fromNumber(1, 9),
          throwsWith<ArgumentError>(
              'Invalid argument (length): must be 1 to 8: 9'));
      expect(
          () => toNumber([]),
          throwsWith<ArgumentError>(
              'Invalid argument (length): must be 1 to 8: 0'));
      expect(
          () => toNumber(List.filled(9, 0)),
          throwsWith<ArgumentError>(
              'Invalid argument (length): must be 1 to 8: 9'));
      expect(
          () => web.fromNumber(1, 0),
          throwsWith<ArgumentError>(
              'Invalid argument (length): must be 1 to 8: 0'));
      expect(
          () => web.fromNumber(1, 9),
          throwsWith<ArgumentError>(
              'Invalid argument (length): must be 1 to 8: 9'));
      expect(
          () => web.toNumber([]),
          throwsWith<ArgumentError>(
              'Invalid argument (length): must be 1 to 8: 0'));
      expect(
          () => web.toNumber(List.filled(9, 0)),
          throwsWith<ArgumentError>(
              'Invalid argument (length): must be 1 to 8: 9'));
    });

    test('eight bytes with the top bit set are negative on the VM', () {
      expect(toNumber(List.filled(8, 0xFF)), -1);
      expect(toNumber([0x80, 0, 0, 0, 0, 0, 0, 0], msbFirst: true), -1 << 63);
    }, tags: 'vm-only');
  });

  group('the web half agrees with the 64-bit path', () {
    final values = [
      0, 1, 0xFF, 0x100, 0xFFFF, 0x10000, 0xFFFFFFFF, 0x100000000, //
      0x123456789AB, 0x1FFFFFFFFFFFFF, -1, -2, -0x100000000,
      -0x1FFFFFFFFFFFFF,
    ];

    test('halves', () {
      for (final value in values) {
        expect(web.low32(value), value & 0xFFFFFFFF, reason: '$value');
        expect(web.high32(value), (value >> 32) & 0xFFFFFFFF, reason: '$value');
        // The unsigned value, which wraps back to [value] in 64 bits.
        expect(web.join64(web.high32(value), web.low32(value)), value,
            reason: '$value');
      }
    }, tags: 'vm-only');

    test('fromNumber', () {
      for (final value in values) {
        for (var length = 1; length <= 8; length++) {
          for (final msbFirst in [false, true]) {
            for (final truncate in [false, true]) {
              Object? run(Uint8List Function() f) {
                try {
                  return f();
                } on ArgumentError {
                  return 'rejected';
                }
              }

              expect(
                run(() => web.fromNumber(value, length,
                    msbFirst: msbFirst, truncate: truncate)),
                run(() => fromNumber(value, length,
                    msbFirst: msbFirst, truncate: truncate)),
                reason: '$value, $length, $msbFirst, $truncate',
              );
            }
          }
        }
      }
    }, tags: 'vm-only');

    test('toNumber, below 2^53', () {
      for (var length = 1; length <= 7; length++) {
        final bytes = sample(length);
        for (final msbFirst in [false, true]) {
          expect(web.toNumber(bytes, msbFirst: msbFirst),
              toNumber(bytes, msbFirst: msbFirst));
        }
      }
      final top = [0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0x1F, 0];
      expect(web.toNumber(top), 0x1FFFFFFFFFFFFF);
    });

    test('readUint64 and writeUint64', () {
      for (final value in values) {
        for (final msbFirst in [false, true]) {
          final reason = '$value, $msbFirst';
          final expected = Uint8List(10);
          writeUint64(expected, 1, value, msbFirst: msbFirst);
          final written = Uint8List(10);
          web.writeUint64(written, 1, value, msbFirst: msbFirst);
          expect(written, expected, reason: reason);
          // A plain list with values above 255 is read as its low bytes.
          final plain = [for (final b in expected) b | 0x300];
          for (final List<int> bytes in [expected, plain]) {
            expect(web.readUint64(bytes, 1, msbFirst: msbFirst),
                readUint64(bytes, 1, msbFirst: msbFirst),
                reason: reason);
          }
        }
      }
      expect(
          () => web.readUint64(Uint8List(7), 0),
          throwsWith<RangeError>(
              'RangeError (offset): Invalid value: Valid value range is empty: 0'));
      expect(
          () => web.writeUint64(Uint8List(8), 1, 0),
          throwsWith<RangeError>(
              'RangeError (offset): Invalid value: Only valid value is 0: 1'));
    }, tags: 'vm-only');
  });

  group('read and write words at an offset', () {
    test('reads agree with ByteData at every offset', () {
      final bytes = sample(16);
      final data = ByteData.sublistView(bytes);
      for (var offset = 0; offset <= 8; offset++) {
        for (final msbFirst in [false, true]) {
          final endian = order(msbFirst);
          expect(readUint16(bytes, offset, msbFirst: msbFirst),
              data.getUint16(offset, endian));
          expect(readUint32(bytes, offset, msbFirst: msbFirst),
              data.getUint32(offset, endian));
          expect(readUint32(List.of(bytes), offset, msbFirst: msbFirst),
              data.getUint32(offset, endian));
        }
      }
    });

    test('a plain list is read as the low byte of each element', () {
      final values = [0x101, -1, 0x2FE, 0x180, -128, 0x37F, 0x400, 0x1FF, -2];
      final data = ByteData.sublistView(Uint8List.fromList(values));
      for (var offset = 0; offset <= 1; offset++) {
        for (final msbFirst in [false, true]) {
          final endian = order(msbFirst);
          final reason = 'offset $offset, msbFirst $msbFirst';
          expect(readUint16(values, offset, msbFirst: msbFirst),
              data.getUint16(offset, endian),
              reason: reason);
          expect(readUint32(values, offset, msbFirst: msbFirst),
              data.getUint32(offset, endian),
              reason: reason);
          // dart2js has no ByteData.getUint64.
          if (!isWeb) {
            expect(readUint64(values, offset, msbFirst: msbFirst),
                data.getUint64(offset, endian),
                reason: reason);
          }
        }
      }
    });

    test('readUint64 agrees with ByteData', () {
      final bytes = sample(16);
      final data = ByteData.sublistView(bytes);
      for (var offset = 0; offset <= 8; offset++) {
        for (final msbFirst in [false, true]) {
          expect(readUint64(bytes, offset, msbFirst: msbFirst),
              data.getUint64(offset, order(msbFirst)));
        }
      }
    }, tags: 'vm-only');

    test('readUint64 below 2^53', () {
      final bytes = [9, 1, 2, 3, 4, 5, 6, 0x1F, 0, 9];
      expect(readUint64(bytes, 1), 0x1F060504030201);
      expect(readUint64([0, 0x1F, 6, 5, 4, 3, 2, 1], 0, msbFirst: true),
          0x1F060504030201);
      expect(readUint64([0x101, 0, 0, 0, 0, 0, 0, 0], 0), 1);
    });

    test('writes agree with ByteData', () {
      for (var offset = 0; offset <= 8; offset++) {
        for (final msbFirst in [false, true]) {
          final endian = order(msbFirst);
          final bytes = Uint8List(16);
          final data = ByteData.sublistView(bytes);
          writeUint16(bytes, offset, 0x1A2B3, msbFirst: msbFirst);
          expect(data.getUint16(offset, endian), 0xA2B3);
          writeUint32(bytes, offset, 0x1A2B3C4D5, msbFirst: msbFirst);
          expect(data.getUint32(offset, endian), 0xA2B3C4D5);
          writeUint64(bytes, offset, 0x1F2E3D4C5B6A79, msbFirst: msbFirst);
          expect(
              readUint64(bytes, offset, msbFirst: msbFirst), 0x1F2E3D4C5B6A79);
        }
      }
    });

    test('writeUint64 writes a negative value as its two\'s complement', () {
      final bytes = List.filled(8, 0);
      writeUint64(bytes, 0, -2);
      expect(bytes, [0xFE, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF]);
      writeUint64(bytes, 0, -0x100000000, msbFirst: true);
      expect(bytes, [0xFF, 0xFF, 0xFF, 0xFF, 0, 0, 0, 0]);
    });

    test('a word outside the list is rejected and nothing is written', () {
      final bytes = Uint8List(6);
      expect(
          () => readUint16(bytes, 5),
          throwsWith<RangeError>(
              'RangeError (offset): Invalid value: Not in inclusive range 0..4: 5'));
      expect(
          () => readUint32(bytes, 3),
          throwsWith<RangeError>(
              'RangeError (offset): Invalid value: Not in inclusive range 0..2: 3'));
      expect(
          () => readUint32(bytes, -1),
          throwsWith<RangeError>(
              'RangeError (offset): Invalid value: Not in inclusive range 0..2: -1'));
      expect(
          () => readUint64(bytes, 0),
          throwsWith<RangeError>(
              'RangeError (offset): Invalid value: Valid value range is empty: 0'));
      expect(
          () => writeUint16(bytes, 5, 0xFFFF),
          throwsWith<RangeError>(
              'RangeError (offset): Invalid value: Not in inclusive range 0..4: 5'));
      expect(
          () => writeUint32(bytes, 3, 0xFFFFFFFF),
          throwsWith<RangeError>(
              'RangeError (offset): Invalid value: Not in inclusive range 0..2: 3'));
      expect(
          () => writeUint64(bytes, -1, -1),
          throwsWith<RangeError>(
              'RangeError (offset): Invalid value: Valid value range is empty: -1'));
      expect(bytes, everyElement(0));
      expect(readUint32(bytes, 2), 0);
    });
  });
}
