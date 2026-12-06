// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:base_codecs/base_codecs.dart' as bc;
import 'package:convertlib/convertlib.dart';

import 'package:microbench/microbench.dart';

class ConvertlibBase85Encode extends SyncBenchmark {
  final Uint8List input;

  ConvertlibBase85Encode(int size)
      : input = Uint8List.fromList(List.filled(size, 0x3f)),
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
      : input = Uint8List.fromList(List.filled(size, 0x3f)),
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
      : input = Uint8List.fromList(List.filled(size, 0x3f)),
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
      : input = Uint8List.fromList(List.filled(size, 0x3f)),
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
      : input = Uint8List.fromList(List.filled(size, 0x3f)),
        super('convertlib', size);

  @override
  Object? run() {
    return toBase85(input, codec: Base85Codec.z85);
  }
}

class BaseCodecsZ85Encode extends SyncBenchmark {
  final Uint8List input;

  BaseCodecsZ85Encode(int size)
      : input = Uint8List.fromList(List.filled(size, 0x3f)),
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
      : input = Uint8List.fromList(List.filled(size, 0x3f)),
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
      : input = Uint8List.fromList(List.filled(size, 0x3f)),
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

void main() async {
  print('--------- Base-85 ----------');
  for (var size in [1 << 20, 1 << 10, 1 << 5]) {
    print('---- encode: ${formatSize(size)} ----');
    await ConvertlibBase85Encode(size).measureDiff([
      BaseCodecsBase85Encode(size),
    ]);
    print('---- decode: ${formatSize(size)} ----');
    await ConvertlibBase85Decode(size).measureDiff([
      BaseCodecsBase85Decode(size),
    ]);
    print('---- encode z85: ${formatSize(size)} ----');
    await ConvertlibZ85Encode(size).measureDiff([
      BaseCodecsZ85Encode(size),
    ]);
    print('---- decode z85: ${formatSize(size)} ----');
    await ConvertlibZ85Decode(size).measureDiff([
      BaseCodecsZ85Decode(size),
    ]);
    print('');
  }
}
