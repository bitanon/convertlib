// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:convert' show latin1;
import 'dart:typed_data';

import 'package:convertlib/convertlib.dart';

import 'package:microbench/microbench.dart';

import '_common.dart';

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

Future<void> main(List<String> args) => microbench(args, () async {
      await measureSizes(
          'Percent',
          {
            'encode': (size) => [
                  ConvertlibPercentEncode(size),
                  DartCorePercentEncode(size),
                ],
            'decode': (size) => [
                  ConvertlibPercentDecode(size),
                  DartCorePercentDecode(size),
                ],
          },
          suiteHeader: 'Operation');
    });
