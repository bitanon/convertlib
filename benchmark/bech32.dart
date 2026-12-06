// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:convertlib/convertlib.dart';

import 'package:microbench/microbench.dart';

// No other pub.dev package in the dev dependencies implements Bech32, so
// these rows have no comparison. Bech32 strings stop at 90 characters, so the
// benchmark uses `Bech32Codec.lightning`, which has no limit.

class ConvertlibBech32Encode extends SyncBenchmark {
  final Uint8List input;

  ConvertlibBech32Encode(int size)
      : input = Uint8List.fromList(List.filled(size, 0x3f)),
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
      : input = Uint8List.fromList(List.filled(size, 0x3f)),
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

void main() async {
  print('--------- Bech32 ----------');
  for (var size in [1 << 20, 1 << 10, 1 << 5]) {
    print('---- encode: ${formatSize(size)} ----');
    await ConvertlibBech32Encode(size).measureRate();
    print('---- decode: ${formatSize(size)} ----');
    await ConvertlibBech32Decode(size).measureRate();
    print('');
  }
}
