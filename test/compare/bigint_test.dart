// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

// BigInt against outside references: other packages, dart:convert and
// dart:core, or the spec's own algorithm written out.

import 'package:convertlib/convertlib.dart';
import 'package:hex/hex.dart' as hexpkg;
import 'package:test/test.dart';

import '../utils.dart';
import 'fuzz.dart';

void main() {
  group('BigInt vs references, random inputs (seed=$seed)', () {
    final rng = seeded();

    test('bigint vs BigInt.parse on hex', () {
      for (int i = 0; i < rounds; ++i) {
        var b = rndBytes(rng, 1 + rng.nextInt(64));
        var expected = BigInt.parse(hexRef(b), radix: 16);
        expect(toBigInt(b, msbFirst: true), expected,
            reason: 'round=$i input=$b');
        expect(toBigInt(b.reversed.toList()), expected,
            reason: 'round=$i input=$b');
      }
    });

    test('fromBigInt vs hex of toRadixString', () {
      for (int i = 0; i < rounds; ++i) {
        var value =
            BigInt.parse(hexRef(rndBytes(rng, 1 + rng.nextInt(64))), radix: 16);
        var h = value.toRadixString(16);
        if (h.length.isOdd) h = '0$h';
        expect(fromBigInt(value, msbFirst: true), hexpkg.HEX.decode(h),
            reason: 'round=$i value=$value');
      }
    });
  });

  // toBigInt builds the value by splitting the bytes in halves (6-byte
  // leaves). The expected value comes from BigInt.parse over hex digits
  // formatted here, independent of the code under test.
  group('toBigInt vs BigInt.parse of the hex digits', () {
    BigInt reference(List<int> bytes, bool msbFirst) {
      final ordered = msbFirst ? bytes : bytes.reversed.toList();
      final hex = ordered
          .map((x) => (x & 0xFF).toRadixString(16).padLeft(2, '0'))
          .join();
      return BigInt.parse(hex, radix: 16);
    }

    final sizes = [for (int n = 1; n <= 64; n++) n, 255, 1000, 4096];
    for (final msbFirst in [true, false]) {
      test(msbFirst ? 'msbFirst' : 'lsbFirst', () {
        for (final n in sizes) {
          final bytes = randomBytes(n);
          expect(
              toBigInt(bytes, msbFirst: msbFirst), reference(bytes, msbFirst),
              reason: 'length $n');
        }
      });
      test('${msbFirst ? 'msbFirst' : 'lsbFirst'} all 0xFF and all 0', () {
        for (final n in sizes) {
          final ff = List<int>.filled(n, 0xFF);
          expect(toBigInt(ff, msbFirst: msbFirst),
              (BigInt.one << (8 * n)) - BigInt.one,
              reason: 'length $n');
          expect(
              toBigInt(List<int>.filled(n, 0), msbFirst: msbFirst), BigInt.zero,
              reason: 'length $n');
        }
      });
    }
    test('uses only the low 8 bits of each element', () {
      final wide = [0x1FF, -1, 0x100, 0x12345678, 0x80];
      for (final msbFirst in [true, false]) {
        expect(toBigInt(wide, msbFirst: msbFirst), reference(wide, msbFirst));
      }
    });
    test('accepts a non-List Iterable', () {
      final bytes = randomBytes(20);
      expect(toBigInt(bytes.map((x) => x), msbFirst: true),
          reference(bytes, true));
    });
  });

  // fromBigInt reads 48 bits a step, after splitting values above 96 bytes
  // in halves. The value comes from BigInt.parse over hex digits formatted
  // here, so the expected bytes are the input bytes themselves.
  group('fromBigInt vs BigInt.parse of the hex digits', () {
    BigInt parse(List<int> msbBytes) => BigInt.parse(
        msbBytes.map((x) => x.toRadixString(16).padLeft(2, '0')).join(),
        radix: 16);

    // around the 6-byte step, the 96-byte leaf, and deep splits
    final sizes = [
      for (int n = 1; n <= 64; n++) n,
      for (int n = 90; n <= 103; n++) n,
      255, 385, 1000, 4096, //
    ];
    List<List<int>> patterns(int n) => [
          [1 + (randomBytes(1)[0] % 255), ...randomBytes(n - 1)],
          List<int>.filled(n, 0xFF),
          List<int>.filled(n, 0x80), // payload bits zero under every top bit
          [0x80, ...List<int>.filled(n - 1, 0)], // 2^(8n-1)
        ];
    for (final msbFirst in [true, false]) {
      test(msbFirst ? 'msbFirst' : 'lsbFirst', () {
        for (final n in sizes) {
          for (final bytes in patterns(n)) {
            expect(fromBigInt(parse(bytes), msbFirst: msbFirst),
                msbFirst ? bytes : bytes.reversed.toList(),
                reason: 'length $n, ${bytes.take(2).toList()}');
          }
        }
      });
    }
  });
}
