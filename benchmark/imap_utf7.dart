// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'package:convertlib/convertlib.dart';

import 'package:microbench/microbench.dart';
import 'utf8.dart' show makeText;

// The same mixed text as the UTF-8 benchmark: runs of ASCII letters between
// characters that are encoded, so the output has many short runs. No package
// on pub.dev is a comparable peer, so convertlib runs alone.

class ConvertlibImapUtf7Encode extends SyncBenchmark {
  final String text;

  ConvertlibImapUtf7Encode(int size)
      : text = makeText(size),
        super('convertlib', size);

  @override
  Object? run() {
    return toImapUtf7(text);
  }
}

class ConvertlibImapUtf7Decode extends SyncBenchmark {
  final String text;
  String encoded = '';

  ConvertlibImapUtf7Decode(int size)
      : text = makeText(size),
        super('convertlib', size);

  @override
  void setup() {
    encoded = toImapUtf7(text);
  }

  @override
  Object? run() {
    return fromImapUtf7(encoded);
  }
}

void main() async {
  print('-------- IMAP UTF-7 --------');
  for (var size in [1 << 20, 1 << 10, 1 << 5]) {
    print('---- encode: ${formatSize(size)} ----');
    await ConvertlibImapUtf7Encode(size).measureRate();
    print('---- decode: ${formatSize(size)} ----');
    await ConvertlibImapUtf7Decode(size).measureRate();
    print('');
  }
}
