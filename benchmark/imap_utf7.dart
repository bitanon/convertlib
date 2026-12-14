// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'package:convertlib/convertlib.dart';

import 'package:microbench/microbench.dart';

import '_common.dart';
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

Future<void> main(List<String> args) => microbench(args, () async {
      await measureSizes(
          'IMAP UTF-7',
          {
            'encode': (size) => [
                  ConvertlibImapUtf7Encode(size),
                ],
            'decode': (size) => [
                  ConvertlibImapUtf7Decode(size),
                ],
          },
          suiteHeader: 'Operation');
    });
