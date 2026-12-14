// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:convert' as cvt;
import 'dart:typed_data';

import 'package:convertlib/convertlib.dart';
import 'package:microbench/microbench.dart';

import '_common.dart';

/// [size] characters of [max] or below, from [randomBytes]: the same for
/// every library and every run.
String makeText(int size, int max) {
  final bytes = randomBytes(size);
  for (int i = 0; i < size; ++i) {
    bytes[i] &= max;
  }
  return String.fromCharCodes(bytes);
}

class ConvertlibLatin1Encode extends SyncBenchmark {
  final String text;

  ConvertlibLatin1Encode(int size)
      : text = makeText(size, 0xFF),
        super('convertlib', size);

  @override
  Object? run() => toLatin1(text);
}

class DartLatin1Encode extends SyncBenchmark {
  final String text;

  DartLatin1Encode(int size)
      : text = makeText(size, 0xFF),
        super('dart:convert', size);

  @override
  Object? run() => cvt.latin1.encode(text);
}

class ConvertlibLatin1Decode extends SyncBenchmark {
  final Uint8List bytes;

  ConvertlibLatin1Decode(int size)
      : bytes = toLatin1(makeText(size, 0xFF)),
        super('convertlib', size);

  @override
  Object? run() => fromLatin1(bytes);
}

class DartLatin1Decode extends SyncBenchmark {
  final Uint8List bytes;

  DartLatin1Decode(int size)
      : bytes = toLatin1(makeText(size, 0xFF)),
        super('dart:convert', size);

  @override
  Object? run() => cvt.latin1.decode(bytes);
}

class ConvertlibAsciiEncode extends SyncBenchmark {
  final String text;

  ConvertlibAsciiEncode(int size)
      : text = makeText(size, 0x7F),
        super('convertlib', size);

  @override
  Object? run() => toAscii(text);
}

class DartAsciiEncode extends SyncBenchmark {
  final String text;

  DartAsciiEncode(int size)
      : text = makeText(size, 0x7F),
        super('dart:convert', size);

  @override
  Object? run() => cvt.ascii.encode(text);
}

class ConvertlibAsciiDecode extends SyncBenchmark {
  final Uint8List bytes;

  ConvertlibAsciiDecode(int size)
      : bytes = toAscii(makeText(size, 0x7F)),
        super('convertlib', size);

  @override
  Object? run() => fromAscii(bytes);
}

class DartAsciiDecode extends SyncBenchmark {
  final Uint8List bytes;

  DartAsciiDecode(int size)
      : bytes = toAscii(makeText(size, 0x7F)),
        super('dart:convert', size);

  @override
  Object? run() => cvt.ascii.decode(bytes);
}

Future<void> main(List<String> args) => microbench(args, () async {
      await measureSizes(
        'ISO-8859-1 and ASCII',
        {
          'Latin-1 encode': (size) => [
                ConvertlibLatin1Encode(size),
                DartLatin1Encode(size),
              ],
          'Latin-1 decode': (size) => [
                ConvertlibLatin1Decode(size),
                DartLatin1Decode(size),
              ],
          'ASCII encode': (size) => [
                ConvertlibAsciiEncode(size),
                DartAsciiEncode(size),
              ],
          'ASCII decode': (size) => [
                ConvertlibAsciiDecode(size),
                DartAsciiDecode(size),
              ],
        },
        suiteHeader: 'Operation',
        sizes: [5 << 20, 1 << 10, 1 << 4],
      );
    });
