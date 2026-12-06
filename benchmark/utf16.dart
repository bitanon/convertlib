// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'package:convertlib/convertlib.dart';

import 'package:microbench/microbench.dart';
import 'utf8.dart' show makeText;

// The same mixed text as the UTF-8 benchmark: a quarter of the code points
// are above U+FFFF, so a surrogate pair. No package on pub.dev is a
// comparable peer, so convertlib runs alone.

class ConvertlibUtf16Encode extends SyncBenchmark {
  final String text;

  ConvertlibUtf16Encode(int size)
      : text = makeText(size),
        super('convertlib', size);

  @override
  Object? run() {
    return toUtf16(text);
  }
}

class ConvertlibUtf16Decode extends SyncBenchmark {
  final String text;
  List<int> encoded = const [];

  ConvertlibUtf16Decode(int size)
      : text = makeText(size),
        super('convertlib', size);

  @override
  void setup() {
    encoded = toUtf16(text);
  }

  @override
  Object? run() {
    return fromUtf16(encoded);
  }
}

void main() async {
  print('---------- UTF-16 ----------');
  for (var size in [1 << 20, 1 << 10, 1 << 5]) {
    print('---- encode: ${formatSize(size)} ----');
    await ConvertlibUtf16Encode(size).measureRate();
    print('---- decode: ${formatSize(size)} ----');
    await ConvertlibUtf16Decode(size).measureRate();
    print('');
  }
}
