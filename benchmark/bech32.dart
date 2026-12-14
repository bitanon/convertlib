// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:convertlib/convertlib.dart';

import 'package:microbench/microbench.dart';

import '_common.dart';

// No other pub.dev package in the dev dependencies implements Bech32, so
// these rows have no comparison. Bech32 strings stop at 90 characters, so the
// benchmark uses `Bech32Codec.lightning`, which has no limit.

class ConvertlibBech32Encode extends SyncBenchmark {
  final Uint8List input;

  ConvertlibBech32Encode(int size)
      : input = randomBytes(size),
        super('convertlib', size);

  @override
  Object? run() {
    return toBech32('lnbc', input, codec: Bech32Codec.lightning);
  }
}

class ConvertlibBech32Decode extends SyncBenchmark {
  final Uint8List input;
  String encoded = '';

  ConvertlibBech32Decode(int size)
      : input = randomBytes(size),
        super('convertlib', size);

  @override
  void setup() {
    encoded = toBech32('lnbc', input, codec: Bech32Codec.lightning);
  }

  @override
  Object? run() {
    return fromBech32(encoded, codec: Bech32Codec.lightning).bytes;
  }
}

Future<void> main(List<String> args) => microbench(args, () async {
      await measureSizes(
          'Bech32',
          {
            'encode': (size) => [
                  ConvertlibBech32Encode(size),
                ],
            'decode': (size) => [
                  ConvertlibBech32Decode(size),
                ],
          },
          suiteHeader: 'Operation');
    });
