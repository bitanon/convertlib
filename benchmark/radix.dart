// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:convertlib/convertlib.dart';

import '_base.dart';

/// Radix conversion is quadratic in the input size, so the payload is capped
/// at this many bytes, and throughput is reported for the capped payload.
const int radixMaxSize = 1 << 10;

/// The payload sizes for this file's own [main].
final radixSizes = [1 << 10, 1 << 8, 1 << 5];

int _capped(int size) => size < radixMaxSize ? size : radixMaxSize;

// Radix 36 with the digits of `BigInt.toRadixString`, so both sides produce
// the same string. It takes the generic path of RadixEncoder: only Base-58
// has a constant-divisor fast path.
final _digits36 = '0123456789abcdefghijklmnopqrstuvwxyz'.codeUnits;
final _encoder36 = RadixEncoder(bits: 6, alphabet: _digits36);
final _decoder36 = RadixDecoder(
  bits: 6,
  alphabet: List<int>.generate(
      0x7b, (c) => _digits36.indexOf(c)), // -1 if not a digit
  radix: 36,
);

class ConvertlibRadix36Encode extends SyncBenchmark {
  final Uint8List input;

  ConvertlibRadix36Encode(int size)
      : input = Uint8List.fromList(List.filled(_capped(size), 0x3f)),
        super('convertlib', _capped(size));

  @override
  dynamic run() {
    return _encoder36.convert(input);
  }
}

/// `BigInt.toRadixString(36)` of the bytes as a big-endian number.
class BigIntRadix36Encode extends SyncBenchmark {
  final Uint8List input;

  BigIntRadix36Encode(int size)
      : input = Uint8List.fromList(List.filled(_capped(size), 0x3f)),
        super('BigInt', _capped(size));

  @override
  dynamic run() {
    return toBigInt(input, msbFirst: true).toRadixString(36);
  }
}

class ConvertlibRadix36Decode extends SyncBenchmark {
  final Uint8List input;
  Uint8List encoded = Uint8List(0);

  ConvertlibRadix36Decode(int size)
      : input = Uint8List.fromList(List.filled(_capped(size), 0x3f)),
        super('convertlib', _capped(size));

  @override
  void setup() {
    encoded = _encoder36.convert(input);
  }

  @override
  dynamic run() {
    return _decoder36.convert(encoded);
  }
}

/// `BigInt.parse(radix: 36)` back to big-endian bytes.
class BigIntRadix36Decode extends SyncBenchmark {
  final Uint8List input;
  String encoded = '';

  BigIntRadix36Decode(int size)
      : input = Uint8List.fromList(List.filled(_capped(size), 0x3f)),
        super('BigInt', _capped(size));

  @override
  void setup() {
    encoded = String.fromCharCodes(_encoder36.convert(input));
  }

  @override
  dynamic run() {
    return fromBigInt(BigInt.parse(encoded, radix: 36), msbFirst: true);
  }
}

void main() async {
  print('--------- Radix-36 ----------');
  for (var size in radixSizes) {
    print('---- encode: ${formatSize(size)} ----');
    await ConvertlibRadix36Encode(size).measureDiff([
      BigIntRadix36Encode(size),
    ]);
    print('---- decode: ${formatSize(size)} ----');
    await ConvertlibRadix36Decode(size).measureDiff([
      BigIntRadix36Decode(size),
    ]);
    print('');
  }
}
