// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:convert' show latin1;
import 'dart:typed_data';

import 'package:convertlib/convertlib.dart';

import 'package:microbench/microbench.dart';

// Every byte value in turn, so about a quarter are written as they are and
// the rest as `%XX`. `dart:core` encodes a string, not bytes, so its input is
// the same bytes as a latin1 string, and both sides use the form variant,
// which `Uri.encodeQueryComponent` implements.

Uint8List _bytes(int size) =>
    Uint8List.fromList(List.generate(size, (i) => i & 0xFF));

class ConvertlibPercentEncode extends SyncBenchmark {
  final Uint8List input;

  ConvertlibPercentEncode(int size)
      : input = _bytes(size),
        super('convertlib', size);

  @override
  Object? run() {
    return toPercent(input, form: true);
  }
}

class DartCorePercentEncode extends SyncBenchmark {
  final String input;

  DartCorePercentEncode(int size)
      : input = String.fromCharCodes(_bytes(size)),
        super('dart:core', size);

  @override
  Object? run() {
    return Uri.encodeQueryComponent(input, encoding: latin1);
  }
}

class ConvertlibPercentDecode extends SyncBenchmark {
  final Uint8List input;
  String encoded = '';

  ConvertlibPercentDecode(int size)
      : input = _bytes(size),
        super('convertlib', size);

  @override
  void setup() {
    encoded = toPercent(input, form: true);
  }

  @override
  Object? run() {
    return fromPercent(encoded, form: true);
  }
}

class DartCorePercentDecode extends SyncBenchmark {
  final Uint8List input;
  String encoded = '';

  DartCorePercentDecode(int size)
      : input = _bytes(size),
        super('dart:core', size);

  @override
  void setup() {
    encoded = toPercent(input, form: true);
  }

  @override
  Object? run() {
    return Uri.decodeQueryComponent(encoded, encoding: latin1);
  }
}

void main() async {
  print('--------- Percent ----------');
  for (var size in [1 << 20, 1 << 10, 1 << 5]) {
    print('---- encode: ${formatSize(size)} ----');
    await ConvertlibPercentEncode(size).measureDiff([
      DartCorePercentEncode(size),
    ]);
    print('---- decode: ${formatSize(size)} ----');
    await ConvertlibPercentDecode(size).measureDiff([
      DartCorePercentDecode(size),
    ]);
    print('');
  }
}
