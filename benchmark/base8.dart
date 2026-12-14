// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:convertlib/convertlib.dart';

import 'package:microbench/microbench.dart';

import '_common.dart';

class ConvertlibOctalEncode extends SyncBenchmark {
  final Uint8List input;

  ConvertlibOctalEncode(int size)
      : input = randomBytes(size),
        super('convertlib', size);

  @override
  Object? run() {
    return toOctal(input);
  }
}

class ConvertlibOctalDecode extends SyncBenchmark {
  final Uint8List input;
  String encoded = '';

  ConvertlibOctalDecode(int size)
      : input = randomBytes(size),
        super('convertlib', size);

  @override
  void setup() {
    encoded = toOctal(input);
  }

  @override
  Object? run() {
    return fromOctal(encoded);
  }
}

Future<void> main(List<String> args) => microbench(args, () async {
      await measureSizes(
          'Base-8 (Octal)',
          {
            'encode': (size) => [
                  ConvertlibOctalEncode(size),
                ],
            'decode': (size) => [
                  ConvertlibOctalDecode(size),
                ],
          },
          suiteHeader: 'Operation');
    });
