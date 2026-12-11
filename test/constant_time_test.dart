// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:collection';
import 'dart:typed_data';

import 'package:convertlib/convertlib.dart';
import 'package:test/test.dart';

/// A read-only list that counts how many times its elements are read.
class _CountingList extends ListBase<int> {
  final List<int> _list;
  int reads = 0;

  _CountingList(this._list);

  @override
  int get length => _list.length;

  @override
  set length(int n) => throw UnsupportedError('read-only');

  @override
  int operator [](int i) {
    reads++;
    return _list[i];
  }

  @override
  void operator []=(int i, int v) => throw UnsupportedError('read-only');
}

class _Collector extends ByteCollector {
  @override
  final Uint8List bytes;

  _Collector(this.bytes);
}

void main() {
  group('constantTimeEquals', () {
    test('identical instance is equal', () {
      final a = [1, 2, 3];
      expect(constantTimeEquals(a, a), isTrue);
    });

    test('equal content in distinct lists', () {
      expect(constantTimeEquals([1, 2, 3], [1, 2, 3]), isTrue);
      expect(constantTimeEquals(<int>[], <int>[]), isTrue);
      expect(
        constantTimeEquals(Uint8List.fromList([9, 8, 7]), [9, 8, 7]),
        isTrue,
      );
    });

    test('different length is not equal', () {
      expect(constantTimeEquals([1, 2, 3], [1, 2]), isFalse);
      expect(constantTimeEquals([1, 2], [1, 2, 3]), isFalse);
    });

    test('same length but differing content is not equal', () {
      expect(constantTimeEquals([1, 2, 3], [1, 2, 4]), isFalse);
      // Difference in the first element (would fail an early-exit compare too).
      expect(constantTimeEquals([9, 2, 3], [1, 2, 3]), isFalse);
    });

    // `==` on int is exact on every platform, so it is the reference. On the
    // web, `^` keeps only the low 32 bits, which equal for most pairs here.
    test('compares whole integers on every platform', () {
      const values = [
        0, 1, 5, 255, 256, -1, -256, 0x7FFFFFFF, 0x80000000, 0xFFFFFFFF, //
        0x100000000, 0x100000005, -0x100000000, -0xFFFFFFFF, 0x1FFFFF00000005,
        0x1FFFFFFFFFFFFF, -0x1FFFFFFFFFFFFF, 0x1FFFFFFFFFFFFE,
      ];
      for (final x in values) {
        for (final y in values) {
          expect(constantTimeEquals([x], [y]), x == y, reason: '$x, $y');
          expect(constantTimeEquals([7, x, 9], [7, y, 9]), x == y,
              reason: '$x, $y');
        }
      }
    });

    test('reads every element of both lists, wherever they differ', () {
      final x = List<int>.generate(64, (i) => i);
      for (final at in [-1, 0, 1, 32, 63]) {
        final y = List<int>.of(x);
        if (at >= 0) y[at] ^= 1;
        final a = _CountingList(x), b = _CountingList(y);
        expect(constantTimeEquals(a, b), at < 0, reason: '$at');
        expect([a.reads, b.reads], [64, 64], reason: '$at');

        final c = _CountingList(y);
        expect(_Collector(Uint8List.fromList(x)).isEqual(c), at < 0,
            reason: '$at');
        expect(c.reads, 64, reason: '$at');
      }
    });
  });
}
