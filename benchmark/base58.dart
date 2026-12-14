// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:base_codecs/base_codecs.dart' as bc;
import 'package:convertlib/convertlib.dart';

import 'package:microbench/microbench.dart';

import '_common.dart';

/// Base-58 converts the whole input as one big number, so its cost grows with
/// the square of the input size: one 1 MB conversion would take minutes. The
/// payload is capped at this many bytes, and throughput is reported for the
/// capped payload.
const int base58MaxSize = 1 << 10;

/// The payload sizes for this file's own [main].
final base58Sizes = [1 << 10, 1 << 8, 1 << 5];

int _capped(int size) => size < base58MaxSize ? size : base58MaxSize;

class ConvertlibBase58Encode extends SyncBenchmark {
  final Uint8List input;

  ConvertlibBase58Encode(int size)
      : input = randomBytes(_capped(size)),
        super('convertlib', _capped(size));

  @override
  Object? run() {
    return toBase58(input);
  }
}

class BaseCodecsBase58Encode extends SyncBenchmark {
  final Uint8List input;

  BaseCodecsBase58Encode(int size)
      : input = randomBytes(_capped(size)),
        super('base_codecs', _capped(size));

  @override
  Object? run() {
    return bc.base58BitcoinEncode(input);
  }
}

class ConvertlibBase58Decode extends SyncBenchmark {
  final Uint8List input;
  String encoded = '';

  ConvertlibBase58Decode(int size)
      : input = randomBytes(_capped(size)),
        super('convertlib', _capped(size));

  @override
  void setup() {
    encoded = toBase58(input);
  }

  @override
  Object? run() {
    return fromBase58(encoded);
  }
}

class BaseCodecsBase58Decode extends SyncBenchmark {
  final Uint8List input;
  String encoded = '';

  BaseCodecsBase58Decode(int size)
      : input = randomBytes(_capped(size)),
        super('base_codecs', _capped(size));

  @override
  void setup() {
    encoded = toBase58(input);
  }

  @override
  Object? run() {
    return bc.base58BitcoinDecode(encoded);
  }
}

Future<void> main(List<String> args) => microbench(args, () async {
      await measureSizes(
          'Base-58',
          {
            'encode': (size) => [
                  ConvertlibBase58Encode(size),
                  BaseCodecsBase58Encode(size),
                ],
            'decode': (size) => [
                  ConvertlibBase58Decode(size),
                  BaseCodecsBase58Decode(size),
                ],
          },
          suiteHeader: 'Operation',
          sizes: base58Sizes);
    });
