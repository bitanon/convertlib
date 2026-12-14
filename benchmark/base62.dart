// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:base_x/base_x.dart' as bx;
import 'package:convertlib/convertlib.dart';

import 'package:microbench/microbench.dart';

import '_common.dart';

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
      : input = randomBytes(_capped(size)),
        super('convertlib', _capped(size));

  @override
  Object? run() {
    return toBase62(input);
  }
}

class BaseXBase62Encode extends SyncBenchmark {
  final Uint8List input;

  BaseXBase62Encode(int size)
      : input = randomBytes(_capped(size)),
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
      : input = randomBytes(_capped(size)),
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
      : input = randomBytes(_capped(size)),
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

Future<void> main(List<String> args) => microbench(args, () async {
      await measureSizes(
          'Base-62',
          {
            'encode': (size) => [
                  ConvertlibBase62Encode(size),
                  BaseXBase62Encode(size),
                ],
            'decode': (size) => [
                  ConvertlibBase62Decode(size),
                  BaseXBase62Decode(size),
                ],
          },
          suiteHeader: 'Operation',
          sizes: base62Sizes);
    });
