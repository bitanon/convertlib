// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'package:convertlib/convertlib.dart';

import 'package:microbench/microbench.dart';

import '_common.dart';

// No other pub.dev package in the dev dependencies implements Punycode, so
// these rows have no comparison. Bootstring is quadratic in the length of one
// string, so the input is a domain name of short labels, as IDNA uses it, and
// the time grows linearly with [size].

/// A domain name of about [size] characters, with labels like `bücher-straße`.
String _domain(int size) {
  const label = 'bücher-straße';
  final out = StringBuffer();
  while (out.length + label.length < size) {
    out
      ..write(label)
      ..write('.');
  }
  return out.toString();
}

class ConvertlibPunycodeEncode extends SyncBenchmark {
  final String input;

  ConvertlibPunycodeEncode(int size)
      : input = _domain(size),
        super('convertlib', size);

  @override
  Object? run() {
    return toPunycode(input, domain: true);
  }
}

class ConvertlibPunycodeDecode extends SyncBenchmark {
  final String input;
  String encoded = '';

  ConvertlibPunycodeDecode(int size)
      : input = _domain(size),
        super('convertlib', size);

  @override
  void setup() {
    encoded = toPunycode(input, domain: true);
  }

  @override
  Object? run() {
    return fromPunycode(encoded, domain: true);
  }
}

Future<void> main(List<String> args) => microbench(args, () async {
      await measureSizes(
          'Punycode',
          {
            'encode': (size) => [
                  ConvertlibPunycodeEncode(size),
                ],
            'decode': (size) => [
                  ConvertlibPunycodeDecode(size),
                ],
          },
          suiteHeader: 'Operation');
    });
