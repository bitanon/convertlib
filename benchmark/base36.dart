// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:convertlib/convertlib.dart';

import 'package:microbench/microbench.dart';

/// Base-36 is quadratic in the input size, so the payload is capped
/// at this many bytes, and throughput is reported for the capped payload.
const int base36MaxSize = 1 << 10;

/// The payload sizes for this file's own [main].
final base36Sizes = [1 << 10, 1 << 8, 1 << 5];

int _capped(int size) => size < base36MaxSize ? size : base36MaxSize;

class ConvertlibBase36Encode extends SyncBenchmark {
  final Uint8List input;

  ConvertlibBase36Encode(int size)
      : input = Uint8List.fromList(List.filled(_capped(size), 0x3f)),
        super('convertlib', _capped(size));

  @override
  Object? run() {
    return toBase36(input);
  }
}

/// `BigInt.toRadixString(36)` of the bytes as a big-endian number.
class BigIntBase36Encode extends SyncBenchmark {
  final Uint8List input;

  BigIntBase36Encode(int size)
      : input = Uint8List.fromList(List.filled(_capped(size), 0x3f)),
        super('BigInt', _capped(size));

  @override
  Object? run() {
    return toBigInt(input, msbFirst: true).toRadixString(36);
  }
}

class ConvertlibBase36Decode extends SyncBenchmark {
  final Uint8List input;
  String encoded = '';

  ConvertlibBase36Decode(int size)
      : input = Uint8List.fromList(List.filled(_capped(size), 0x3f)),
        super('convertlib', _capped(size));

  @override
  void setup() {
    encoded = toBase36(input);
  }

  @override
  Object? run() {
    return fromBase36(encoded);
  }
}

/// `BigInt.parse(radix: 36)` back to big-endian bytes.
class BigIntBase36Decode extends SyncBenchmark {
  final Uint8List input;
  String encoded = '';

  BigIntBase36Decode(int size)
      : input = Uint8List.fromList(List.filled(_capped(size), 0x3f)),
        super('BigInt', _capped(size));

  @override
  void setup() {
    encoded = toBase36(input);
  }

  @override
  Object? run() {
    return fromBigInt(BigInt.parse(encoded, radix: 36), msbFirst: true);
  }
}

void main() async {
  print('--------- Base-36 ----------');
  for (var size in base36Sizes) {
    print('---- encode: ${formatSize(size)} ----');
    await ConvertlibBase36Encode(size).measureDiff([
      BigIntBase36Encode(size),
    ]);
    print('---- decode: ${formatSize(size)} ----');
    await ConvertlibBase36Decode(size).measureDiff([
      BigIntBase36Decode(size),
    ]);
    print('');
  }
}
