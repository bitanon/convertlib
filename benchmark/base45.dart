// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:convertlib/convertlib.dart';

import 'package:microbench/microbench.dart';

// No other pub.dev package in the dev dependencies implements Base-45, so
// these rows have no comparison.

class ConvertlibBase45Encode extends SyncBenchmark {
  final Uint8List input;

  ConvertlibBase45Encode(int size)
      : input = Uint8List.fromList(List.filled(size, 0x3f)),
        super('convertlib', size);

  @override
  Object? run() {
    return toBase45(input);
  }
}

class ConvertlibBase45Decode extends SyncBenchmark {
  final Uint8List input;
  String encoded = '';

  ConvertlibBase45Decode(int size)
      : input = Uint8List.fromList(List.filled(size, 0x3f)),
        super('convertlib', size);

  @override
  void setup() {
    encoded = toBase45(input);
  }

  @override
  Object? run() {
    return fromBase45(encoded);
  }
}

void main() async {
  print('--------- Base-45 ----------');
  for (var size in [1 << 20, 1 << 10, 1 << 5]) {
    print('---- encode: ${formatSize(size)} ----');
    await ConvertlibBase45Encode(size).measureRate();
    print('---- decode: ${formatSize(size)} ----');
    await ConvertlibBase45Decode(size).measureRate();
    print('');
  }
}
