// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:convert' as cvt;
import 'dart:typed_data';

import 'package:convertlib/convertlib.dart';

import 'package:microbench/microbench.dart';

import '_common.dart';

class ConvertlibBase64Encode extends SyncBenchmark {
  final Uint8List input;

  ConvertlibBase64Encode(int size)
      : input = randomBytes(size),
        super('convertlib', size);

  @override
  Object? run() {
    return toBase64(input);
  }
}

/// `padding: false` on a padded codec, which encodes with padding and then
/// strips it. Every benchmark size leaves a partial group, so there is always
/// padding to strip.
class ConvertlibBase64EncodeStripped extends SyncBenchmark {
  final Uint8List input;

  ConvertlibBase64EncodeStripped(int size)
      : input = randomBytes(size),
        super('convertlib (strip)', size);

  @override
  Object? run() {
    return toBase64(input, codec: Base64Codec.standard, padding: false);
  }
}

class ConvertBase64Encode extends SyncBenchmark {
  final Uint8List input;

  ConvertBase64Encode(int size)
      : input = randomBytes(size),
        super('dart:convert', size);

  @override
  Object? run() {
    return cvt.base64.encode(input);
  }
}

class ConvertlibBase64Decode extends SyncBenchmark {
  final Uint8List input;
  String encoded = '';

  ConvertlibBase64Decode(int size)
      : input = randomBytes(size),
        super('convertlib', size);

  @override
  void setup() {
    encoded = toBase64(input);
  }

  @override
  Object? run() {
    return fromBase64(encoded);
  }
}

class ConvertBase64Decode extends SyncBenchmark {
  final Uint8List input;
  String encoded = '';

  ConvertBase64Decode(int size)
      : input = randomBytes(size),
        super('dart:convert', size);

  @override
  void setup() {
    encoded = toBase64(input);
  }

  @override
  Object? run() {
    return cvt.base64.decode(encoded);
  }
}

Future<void> main(List<String> args) => microbench(args, () async {
      await measureSizes(
          'Base-64',
          {
            'encode': (size) => [
                  ConvertlibBase64Encode(size),
                  ConvertBase64Encode(size),
                ],
            'encode, padding stripped': (size) => [
                  ConvertlibBase64EncodeStripped(size),
                  ConvertlibBase64Encode(size),
                ],
            'decode': (size) => [
                  ConvertlibBase64Decode(size),
                  ConvertBase64Decode(size),
                ],
          },
          suiteHeader: 'Operation');
    });
