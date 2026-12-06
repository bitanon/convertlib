// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:convert' as cvt;
import 'dart:typed_data';

import 'package:convertlib/convertlib.dart';

import 'package:microbench/microbench.dart';

class ConvertlibBase64Encode extends SyncBenchmark {
  final Uint8List input;

  ConvertlibBase64Encode(int size)
      : input = Uint8List.fromList(List.filled(size, 0x3f)),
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
      : input = Uint8List.fromList(List.filled(size, 0x3f)),
        super('convertlib (strip)', size);

  @override
  Object? run() {
    return toBase64(input, codec: Base64Codec.standard, padding: false);
  }
}

class ConvertBase64Encode extends SyncBenchmark {
  final Uint8List input;

  ConvertBase64Encode(int size)
      : input = Uint8List.fromList(List.filled(size, 0x3f)),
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
      : input = Uint8List.fromList(List.filled(size, 0x3f)),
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
      : input = Uint8List.fromList(List.filled(size, 0x3f)),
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

void main() async {
  print('--------- Base-64 ----------');
  for (var size in [1 << 20, 1 << 10, 1 << 5]) {
    print('---- encode: ${formatSize(size)} ----');
    await ConvertlibBase64Encode(size).measureDiff([
      ConvertBase64Encode(size),
    ]);
    print('---- encode, padding stripped: ${formatSize(size)} ----');
    await ConvertlibBase64EncodeStripped(size).measureDiff([
      ConvertlibBase64Encode(size),
    ]);
    print('---- decode: ${formatSize(size)} ----');
    await ConvertlibBase64Decode(size).measureDiff([
      ConvertBase64Decode(size),
    ]);
    print('');
  }
}
