// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'package:charset/charset.dart' as cs;
import 'package:convertlib/convertlib.dart';
import 'package:microbench/microbench.dart';

import '_common.dart';
import 'utf8.dart' show makeText;

// The same mixed text as the UTF-8 benchmark: a quarter of the code points
// are above U+FFFF. `charset` is the peer: its explicit big-endian
// calls write and read the same bytes as convertlib's defaults, with no byte
// order mark.

class ConvertlibUtf32Encode extends SyncBenchmark {
  final String text;

  ConvertlibUtf32Encode(int size)
      : text = makeText(size),
        super('convertlib', size);

  @override
  Object? run() {
    return toUtf32(text);
  }
}

class ConvertlibUtf32Decode extends SyncBenchmark {
  final String text;
  List<int> encoded = const [];

  ConvertlibUtf32Decode(int size)
      : text = makeText(size),
        super('convertlib', size);

  @override
  void setup() {
    encoded = toUtf32(text);
  }

  @override
  Object? run() {
    return fromUtf32(encoded);
  }
}

class CharsetUtf32Encode extends SyncBenchmark {
  final String text;
  final cs.Utf32Encoder encoder = const cs.Utf32Encoder();

  CharsetUtf32Encode(int size)
      : text = makeText(size),
        super('charset', size);

  @override
  Object? run() {
    return encoder.encodeUtf32Be(text);
  }
}

class CharsetUtf32Decode extends SyncBenchmark {
  final String text;
  final cs.Utf32Decoder decoder = const cs.Utf32Decoder();
  List<int> encoded = const [];

  CharsetUtf32Decode(int size)
      : text = makeText(size),
        super('charset', size);

  @override
  void setup() {
    encoded = toUtf32(text);
  }

  @override
  Object? run() {
    return decoder.decodeUtf32Be(encoded);
  }
}

Future<void> main(List<String> args) => microbench(args, () async {
      await measureSizes(
          'UTF-32',
          {
            'encode': (size) => [
                  ConvertlibUtf32Encode(size),
                  CharsetUtf32Encode(size),
                ],
            'decode': (size) => [
                  ConvertlibUtf32Decode(size),
                  CharsetUtf32Decode(size),
                ],
          },
          suiteHeader: 'Operation');
    });
