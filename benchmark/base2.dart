// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:convertlib/convertlib.dart';

import 'package:microbench/microbench.dart';

import '_common.dart';

class ConvertlibBinaryEncode extends SyncBenchmark {
  final Uint8List input;

  ConvertlibBinaryEncode(int size)
      : input = randomBytes(size),
        super('convertlib', size);

  @override
  Object? run() {
    return toBinary(input);
  }
}

class ConvertlibBinaryDecode extends SyncBenchmark {
  final Uint8List input;
  String encoded = '';

  ConvertlibBinaryDecode(int size)
      : input = randomBytes(size),
        super('convertlib', size);

  @override
  void setup() {
    encoded = toBinary(input);
  }

  @override
  Object? run() {
    return fromBinary(encoded);
  }
}

Future<void> main(List<String> args) => microbench(args, () async {
      await measureSizes(
          'Base-2 (Binary)',
          {
            'encode': (size) => [
                  ConvertlibBinaryEncode(size),
                ],
            'decode': (size) => [
                  ConvertlibBinaryDecode(size),
                ],
          },
          suiteHeader: 'Operation');
    });
