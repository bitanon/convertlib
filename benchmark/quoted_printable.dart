// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:convertlib/convertlib.dart';

import 'package:microbench/microbench.dart';

// Every byte value in turn, so about a third are written as they are and the
// rest as `=XX`, folded into lines of 76 characters. No package on pub.dev
// is a comparable peer, so convertlib runs alone.

Uint8List _bytes(int size) =>
    Uint8List.fromList(List.generate(size, (i) => i & 0xFF));

class ConvertlibQuotedPrintableEncode extends SyncBenchmark {
  final Uint8List input;

  ConvertlibQuotedPrintableEncode(int size)
      : input = _bytes(size),
        super('convertlib', size);

  @override
  Object? run() {
    return toQuotedPrintable(input);
  }
}

class ConvertlibQuotedPrintableDecode extends SyncBenchmark {
  final Uint8List input;
  String encoded = '';

  ConvertlibQuotedPrintableDecode(int size)
      : input = _bytes(size),
        super('convertlib', size);

  @override
  void setup() {
    encoded = toQuotedPrintable(input);
  }

  @override
  Object? run() {
    return fromQuotedPrintable(encoded);
  }
}

void main() async {
  print('----- Quoted-Printable -----');
  for (var size in [1 << 20, 1 << 10, 1 << 5]) {
    print('---- encode: ${formatSize(size)} ----');
    await ConvertlibQuotedPrintableEncode(size).measureRate();
    print('---- decode: ${formatSize(size)} ----');
    await ConvertlibQuotedPrintableDecode(size).measureRate();
    print('');
  }
}
