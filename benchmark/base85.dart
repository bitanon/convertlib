// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:base_codecs/base_codecs.dart' as bc;
import 'package:convertlib/convertlib.dart';

import 'package:microbench/microbench.dart';

import '_common.dart';

class ConvertlibBase85Encode extends SyncBenchmark {
  final Uint8List input;

  ConvertlibBase85Encode(int size)
      : input = randomBytes(size),
        super('convertlib', size);

  @override
  Object? run() {
    return toBase85(input);
  }
}

/// `base_codecs` wraps its Ascii85 output in `<~ ~>`.
class BaseCodecsBase85Encode extends SyncBenchmark {
  final Uint8List input;

  BaseCodecsBase85Encode(int size)
      : input = randomBytes(size),
        super('base_codecs', size);

  @override
  Object? run() {
    return bc.base85AsciiEncode(input);
  }
}

/// Both libraries decode the same framed `<~ ~>` string.
class ConvertlibBase85Decode extends SyncBenchmark {
  final Uint8List input;
  String encoded = '';

  ConvertlibBase85Decode(int size)
      : input = randomBytes(size),
        super('convertlib', size);

  @override
  void setup() {
    encoded = '<~${toBase85(input)}~>';
  }

  @override
  Object? run() {
    return fromBase85(encoded);
  }
}

class BaseCodecsBase85Decode extends SyncBenchmark {
  final Uint8List input;
  String encoded = '';

  BaseCodecsBase85Decode(int size)
      : input = randomBytes(size),
        super('base_codecs', size);

  @override
  void setup() {
    encoded = '<~${toBase85(input)}~>';
  }

  @override
  Object? run() {
    return bc.base85AsciiDecode(encoded);
  }
}

class ConvertlibZ85Encode extends SyncBenchmark {
  final Uint8List input;

  ConvertlibZ85Encode(int size)
      : input = randomBytes(size),
        super('convertlib', size);

  @override
  Object? run() {
    return toBase85(input, codec: Base85Codec.z85);
  }
}

class BaseCodecsZ85Encode extends SyncBenchmark {
  final Uint8List input;

  BaseCodecsZ85Encode(int size)
      : input = randomBytes(size),
        super('base_codecs', size);

  @override
  Object? run() {
    return bc.base85ZEncode(input);
  }
}

class ConvertlibZ85Decode extends SyncBenchmark {
  final Uint8List input;
  String encoded = '';

  ConvertlibZ85Decode(int size)
      : input = randomBytes(size),
        super('convertlib', size);

  @override
  void setup() {
    encoded = toBase85(input, codec: Base85Codec.z85);
  }

  @override
  Object? run() {
    return fromBase85(encoded, codec: Base85Codec.z85);
  }
}

class BaseCodecsZ85Decode extends SyncBenchmark {
  final Uint8List input;
  String encoded = '';

  BaseCodecsZ85Decode(int size)
      : input = randomBytes(size),
        super('base_codecs', size);

  @override
  void setup() {
    encoded = toBase85(input, codec: Base85Codec.z85);
  }

  @override
  Object? run() {
    return bc.base85ZDecode(encoded);
  }
}

Future<void> main(List<String> args) => microbench(args, () async {
      await measureSizes(
          'Base-85',
          {
            'encode': (size) => [
                  ConvertlibBase85Encode(size),
                  BaseCodecsBase85Encode(size),
                ],
            'decode': (size) => [
                  ConvertlibBase85Decode(size),
                  BaseCodecsBase85Decode(size),
                ],
            'encode z85': (size) => [
                  ConvertlibZ85Encode(size),
                  BaseCodecsZ85Encode(size),
                ],
            'decode z85': (size) => [
                  ConvertlibZ85Decode(size),
                  BaseCodecsZ85Decode(size),
                ],
          },
          suiteHeader: 'Operation');
    });
