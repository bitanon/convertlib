// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:base_x/base_x.dart' as bx;
import 'package:convertlib/convertlib.dart';

import 'package:microbench/microbench.dart';

/// Base-62 converts the whole input as one big number, so its cost grows with
/// the square of the input size. The payload is capped at this many bytes,
/// and throughput is reported for the capped payload.
const int base62MaxSize = 1 << 10;

/// The payload sizes for this file's own [main].
final base62Sizes = [1 << 10, 1 << 8, 1 << 5];

int _capped(int size) => size < base62MaxSize ? size : base62MaxSize;

final _baseX = bx.BaseXCodec(
    '0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz');

class ConvertlibBase62Encode extends SyncBenchmark {
  final Uint8List input;

  ConvertlibBase62Encode(int size)
      : input = Uint8List.fromList(List.filled(_capped(size), 0x3f)),
        super('convertlib', _capped(size));

  @override
  Object? run() {
    return toBase62(input);
  }
}

class BaseXBase62Encode extends SyncBenchmark {
  final Uint8List input;

  BaseXBase62Encode(int size)
      : input = Uint8List.fromList(List.filled(_capped(size), 0x3f)),
        super('base_x', _capped(size));

  @override
  Object? run() {
    return _baseX.encode(input);
  }
}

class ConvertlibBase62Decode extends SyncBenchmark {
  final Uint8List input;
  String encoded = '';

  ConvertlibBase62Decode(int size)
      : input = Uint8List.fromList(List.filled(_capped(size), 0x3f)),
        super('convertlib', _capped(size));

  @override
  void setup() {
    encoded = toBase62(input);
  }

  @override
  Object? run() {
    return fromBase62(encoded);
  }
}

class BaseXBase62Decode extends SyncBenchmark {
  final Uint8List input;
  String encoded = '';

  BaseXBase62Decode(int size)
      : input = Uint8List.fromList(List.filled(_capped(size), 0x3f)),
        super('base_x', _capped(size));

  @override
  void setup() {
    encoded = toBase62(input);
  }

  @override
  Object? run() {
    return _baseX.decode(encoded);
  }
}

void main() async {
  print('--------- Base-62 ----------');
  for (var size in base62Sizes) {
    print('---- encode: ${formatSize(size)} ----');
    await ConvertlibBase62Encode(size).measureDiff([
      BaseXBase62Encode(size),
    ]);
    print('---- decode: ${formatSize(size)} ----');
    await ConvertlibBase62Decode(size).measureDiff([
      BaseXBase62Decode(size),
    ]);
    print('');
  }
}
