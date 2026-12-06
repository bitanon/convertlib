// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:convertlib/convertlib.dart';
// pointycastle exposes its BigInt byte helpers only from src/.
// ignore: implementation_imports
import 'package:pointycastle/src/utils.dart' as pc;

import 'package:microbench/microbench.dart';

/// A big-endian byte pattern that avoids leading zeros so the round-trip
/// preserves [size] bytes in both directions.
Uint8List makeBytes(int size) {
  return Uint8List.fromList(
    List.generate(size, (i) => 0x80 | (i & 0x7f)),
  );
}

class ConvertlibBigIntEncode extends SyncBenchmark {
  final Uint8List input;
  final bool msbFirst;

  ConvertlibBigIntEncode(int size, {this.msbFirst = false})
      : input = makeBytes(size),
        super(msbFirst ? 'convertlib (msb)' : 'convertlib', size);

  @override
  Object? run() {
    return toBigInt(input, msbFirst: msbFirst);
  }
}

/// The straightforward alternative to `toBigInt(msbFirst: true)`: format the
/// bytes as hex and let the SDK parse it.
class HexParseBigIntEncode extends SyncBenchmark {
  final Uint8List input;

  HexParseBigIntEncode(int size)
      : input = makeBytes(size),
        super('hex + BigInt.parse', size);

  @override
  Object? run() {
    return BigInt.parse(toHex(input), radix: 16);
  }
}

class ConvertlibBigIntDecode extends SyncBenchmark {
  final Uint8List input;
  final bool msbFirst;
  BigInt value = BigInt.zero;

  ConvertlibBigIntDecode(int size, {this.msbFirst = false})
      : input = makeBytes(size),
        super(msbFirst ? 'convertlib (msb)' : 'convertlib', size);

  @override
  void setup() {
    value = toBigInt(input, msbFirst: msbFirst);
  }

  @override
  Object? run() {
    return fromBigInt(value, msbFirst: msbFirst);
  }
}

/// The straightforward alternative to `fromBigInt(msbFirst: true)`: format
/// the value as hex and decode it. `fromHex` handles an odd digit count.
class HexParseBigIntDecode extends SyncBenchmark {
  final Uint8List input;
  BigInt value = BigInt.zero;

  HexParseBigIntDecode(int size)
      : input = makeBytes(size),
        super('toRadixString + fromHex', size);

  @override
  void setup() {
    value = toBigInt(input, msbFirst: true);
  }

  @override
  Object? run() {
    return fromHex(value.toRadixString(16));
  }
}

/// pointycastle's unsigned big-endian bytes -> BigInt, the helper most Dart
/// crypto code uses. Compare it with `convertlib (msb)`. It ORs in one byte at
/// a time, so its cost grows quadratically with the input length.
class PointyCastleBigIntEncode extends SyncBenchmark {
  final Uint8List input;

  PointyCastleBigIntEncode(int size)
      : input = makeBytes(size),
        super('pointycastle', size);

  @override
  Object? run() {
    return pc.decodeBigIntWithSign(1, input);
  }
}

/// pointycastle's BigInt -> unsigned big-endian bytes. Compare it with
/// `convertlib (msb)`.
class PointyCastleBigIntDecode extends SyncBenchmark {
  final Uint8List input;
  BigInt value = BigInt.zero;

  PointyCastleBigIntDecode(int size)
      : input = makeBytes(size),
        super('pointycastle', size);

  @override
  void setup() {
    value = toBigInt(input, msbFirst: true);
  }

  @override
  Object? run() {
    return pc.encodeBigIntAsUnsigned(value);
  }
}

void main() async {
  print('--------- BigInt ----------');
  for (var size in [1 << 20, 1 << 10, 1 << 5]) {
    print('---- bytes -> BigInt: ${formatSize(size)} ----');
    await ConvertlibBigIntEncode(size).measureDiff([
      ConvertlibBigIntEncode(size, msbFirst: true),
      HexParseBigIntEncode(size),
      // pointycastle is O(n^2); 1MB would take hours.
      if (size <= 1 << 12) PointyCastleBigIntEncode(size),
    ]);
    print('---- BigInt -> bytes: ${formatSize(size)} ----');
    await ConvertlibBigIntDecode(size).measureDiff([
      ConvertlibBigIntDecode(size, msbFirst: true),
      HexParseBigIntDecode(size),
      if (size <= 1 << 12) PointyCastleBigIntDecode(size),
    ]);
    print('');
  }
}
