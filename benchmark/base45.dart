// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:convertlib/convertlib.dart';

import 'package:microbench/microbench.dart';

import '_common.dart';

// No other pub.dev package in the dev dependencies implements Base-45, so
// these rows have no comparison.

class ConvertlibBase45Encode extends SyncBenchmark {
  final Uint8List input;

  ConvertlibBase45Encode(int size)
      : input = randomBytes(size),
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
      : input = randomBytes(size),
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

Future<void> main(List<String> args) => microbench(args, () async {
      await measureSizes(
          'Base-45',
          {
            'encode': (size) => [
                  ConvertlibBase45Encode(size),
                ],
            'decode': (size) => [
                  ConvertlibBase45Decode(size),
                ],
          },
          suiteHeader: 'Operation');
    });
