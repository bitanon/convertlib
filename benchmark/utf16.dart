// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'package:charset/charset.dart' as cs;
import 'package:convertlib/convertlib.dart';
import 'package:microbench/microbench.dart';

import '_common.dart';
import 'utf8.dart' show makeText;

// The same mixed text as the UTF-8 benchmark: a quarter of the code points
// are above U+FFFF, so a surrogate pair. `charset` is the decoding peer: its
// explicit big-endian call reads the same bytes as convertlib's default, with
// no byte order mark. Its encoder is left out: it writes U+FFFD for each half
// of a surrogate pair.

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

class CharsetUtf16Decode extends SyncBenchmark {
  final String text;
  final cs.Utf16Decoder decoder = const cs.Utf16Decoder();
  List<int> encoded = const [];

  CharsetUtf16Decode(int size)
      : text = makeText(size),
        super('charset', size);

  @override
  void setup() {
    encoded = toUtf16(text);
  }

  @override
  Object? run() {
    return decoder.decodeUtf16Be(encoded);
  }
}

Future<void> main(List<String> args) => microbench(args, () async {
      await measureSizes(
          'UTF-16',
          {
            'encode': (size) => [
                  ConvertlibUtf16Encode(size),
                ],
            'decode': (size) => [
                  ConvertlibUtf16Decode(size),
                  CharsetUtf16Decode(size),
                ],
          },
          suiteHeader: 'Operation');
    });
