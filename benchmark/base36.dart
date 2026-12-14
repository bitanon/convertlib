// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:convertlib/convertlib.dart';
// ignore: implementation_imports
import 'package:pointycastle/src/utils.dart' as pc;

import 'package:microbench/microbench.dart';

import '_common.dart';

/// Base-36 is quadratic in the input size, so the payload is capped
/// at this many bytes, and throughput is reported for the capped payload.
const int base36MaxSize = 1 << 10;

/// The payload sizes for this file's own [main].
final base36Sizes = [1 << 10, 1 << 8, 1 << 5];

int _capped(int size) => size < base36MaxSize ? size : base36MaxSize;

class ConvertlibBase36Encode extends SyncBenchmark {
  final Uint8List input;

  ConvertlibBase36Encode(int size)
      : input = randomBytes(_capped(size)),
        super('convertlib', _capped(size));

  @override
  Object? run() {
    return toBase36(input);
  }
}

/// `BigInt.toRadixString(36)` of the bytes as a big-endian number, read by
/// pointycastle so that none of convertlib's code is timed in this row.
class BigIntBase36Encode extends SyncBenchmark {
  final Uint8List input;

  BigIntBase36Encode(int size)
      : input = randomBytes(_capped(size)),
        super('BigInt + pointycastle', _capped(size));

  @override
  Object? run() {
    return pc.decodeBigIntWithSign(1, input).toRadixString(36);
  }
}

class ConvertlibBase36Decode extends SyncBenchmark {
  final Uint8List input;
  String encoded = '';

  ConvertlibBase36Decode(int size)
      : input = randomBytes(_capped(size)),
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

/// `BigInt.parse(radix: 36)` back to big-endian bytes, written by
/// pointycastle so that none of convertlib's code is timed in this row.
class BigIntBase36Decode extends SyncBenchmark {
  final Uint8List input;
  String encoded = '';

  BigIntBase36Decode(int size)
      : input = randomBytes(_capped(size)),
        super('BigInt + pointycastle', _capped(size));

  @override
  void setup() {
    encoded = toBase36(input);
  }

  @override
  Object? run() {
    return pc.encodeBigIntAsUnsigned(BigInt.parse(encoded, radix: 36));
  }
}

Future<void> main(List<String> args) => microbench(args, () async {
      await measureSizes(
          'Base-36',
          {
            'encode': (size) => [
                  ConvertlibBase36Encode(size),
                  BigIntBase36Encode(size),
                ],
            'decode': (size) => [
                  ConvertlibBase36Decode(size),
                  BigIntBase36Decode(size),
                ],
          },
          suiteHeader: 'Operation',
          sizes: base36Sizes);
    });
