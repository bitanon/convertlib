// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:base32/base32.dart' as b32;
import 'package:base_codecs/base_codecs.dart' as bc;
import 'package:convertlib/convertlib.dart';

import 'package:microbench/microbench.dart';

import '_common.dart';

class ConvertlibBase32Encode extends SyncBenchmark {
  final Uint8List input;

  ConvertlibBase32Encode(int size)
      : input = randomBytes(size),
        super('convertlib', size);

  @override
  Object? run() {
    return toBase32(input);
  }
}

/// `padding: false` on a padded codec, which encodes with padding and then
/// strips it. Every benchmark size leaves a partial group, so there is always
/// padding to strip.
class ConvertlibBase32EncodeStripped extends SyncBenchmark {
  final Uint8List input;

  ConvertlibBase32EncodeStripped(int size)
      : input = randomBytes(size),
        super('convertlib (strip)', size);

  @override
  Object? run() {
    return toBase32(input, codec: Base32Codec.standard, padding: false);
  }
}

class BaseCodecsBase32Encode extends SyncBenchmark {
  final Uint8List input;

  BaseCodecsBase32Encode(int size)
      : input = randomBytes(size),
        super('base_codecs', size);

  @override
  Object? run() {
    return bc.base32RfcEncode(input);
  }
}

class Base32PackageEncode extends SyncBenchmark {
  final Uint8List input;

  Base32PackageEncode(int size)
      : input = randomBytes(size),
        super('base32', size);

  @override
  Object? run() {
    return b32.base32.encode(input);
  }
}

class ConvertlibBase32Decode extends SyncBenchmark {
  final Uint8List input;
  String encoded = '';

  ConvertlibBase32Decode(int size)
      : input = randomBytes(size),
        super('convertlib', size);

  @override
  void setup() {
    encoded = toBase32(input);
  }

  @override
  Object? run() {
    return fromBase32(encoded);
  }
}

class BaseCodecsBase32Decode extends SyncBenchmark {
  final Uint8List input;
  String encoded = '';

  BaseCodecsBase32Decode(int size)
      : input = randomBytes(size),
        super('base_codecs', size);

  @override
  void setup() {
    encoded = toBase32(input);
  }

  @override
  Object? run() {
    return bc.base32RfcDecode(encoded);
  }
}

class Base32PackageDecode extends SyncBenchmark {
  final Uint8List input;
  String encoded = '';

  Base32PackageDecode(int size)
      : input = randomBytes(size),
        super('base32', size);

  @override
  void setup() {
    encoded = toBase32(input);
  }

  @override
  Object? run() {
    return b32.base32.decode(encoded);
  }
}

void main(List<String> args) => runMain(args, () async {
      await measureSizes(
          'Base-32',
          {
            'encode': (size) => [
                  ConvertlibBase32Encode(size),
                  BaseCodecsBase32Encode(size),
                  Base32PackageEncode(size),
                ],
            'encode, padding stripped': (size) => [
                  ConvertlibBase32EncodeStripped(size),
                  ConvertlibBase32Encode(size),
                ],
            'decode': (size) => [
                  ConvertlibBase32Decode(size),
                  BaseCodecsBase32Decode(size),
                  Base32PackageDecode(size),
                ],
          },
          groupHeader: 'Operation');
    });
