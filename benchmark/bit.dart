// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:convertlib/convertlib.dart';

import 'package:microbench/microbench.dart';

import '_common.dart';

// Benchmarks the generic `BitEncoder`/`BitDecoder` engine from
// `lib/src/core/bit.dart`. These abstract classes are the reference
// bit-regrouping implementation; every shipped codec overrides `convert` with a
// specialized loop, so nothing on the production hot path actually reaches them.
// This file measures the bare engine directly at the widths the base codecs use
// (8 -> 6/5/4 for encode, 6/5/4 -> 8 for decode), then contrasts it with the
// specialized Base-64 path for scale. Note the diff is not apples-to-apples: the
// alphabet/Base-64 paths additionally do a table lookup and padding that the raw
// engine does not, so treat that section as "engine vs. full codec", not a race.

/// A concrete [BitEncoder] over an arbitrary [source] -> [target] width pair.
class _BitEncoder extends BitEncoder {
  @override
  final int source;
  @override
  final int target;
  const _BitEncoder(this.source, this.target);
}

/// A concrete [BitDecoder] over an arbitrary [source] -> [target] width pair.
class _BitDecoder extends BitDecoder {
  @override
  final int source;
  @override
  final int target;
  const _BitDecoder(this.source, this.target);
}

Uint8List _sample(int size) => randomBytes(size);

class BitEncode extends SyncBenchmark {
  final int target;
  final Uint8List input;
  late final BitEncoder enc = _BitEncoder(8, target);

  BitEncode(int size, this.target)
      : input = _sample(size),
        super('BitEncoder(8->$target)', size);

  @override
  Object? run() {
    return enc.convert(input);
  }
}

class BitDecode extends SyncBenchmark {
  final int source;
  final int _size;
  late final BitDecoder dec = _BitDecoder(source, 8);
  Uint8List encoded = Uint8List(0);

  BitDecode(int size, this.source)
      : _size = size,
        super('BitDecoder($source->8)', size);

  @override
  void setup() {
    // Repack the sample into `source`-bit words to get a valid decode input.
    encoded =
        Uint8List.fromList(_BitEncoder(8, source).convert(_sample(_size)));
  }

  @override
  Object? run() {
    return dec.convert(encoded);
  }
}

// ---- Reference: the specialized Base-64 path over the same 8 <-> 6 work ----

final _b64 = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/'
    .codeUnits;

class SpecializedBase64Encode extends SyncBenchmark {
  final Uint8List input;

  SpecializedBase64Encode(int size)
      : input = _sample(size),
        super('Base64Encoder', size);

  @override
  Object? run() {
    return Base64Codec.standard.encoder.convert(input);
  }
}

class GenericAlphabetEncode extends SyncBenchmark {
  final Uint8List input;
  final AlphabetEncoder enc = AlphabetEncoder(bits: 6, alphabet: _b64);

  GenericAlphabetEncode(int size)
      : input = _sample(size),
        super('AlphabetEncoder(6)', size);

  @override
  Object? run() {
    return enc.convert(input);
  }
}

Future<void> main(List<String> args) => microbench(args, () async {
      await measureSizes(
          'BitEncoder (raw regroup engine)',
          {
            'encode': (size) => [
                  BitEncode(size, 6),
                  BitEncode(size, 5),
                  BitEncode(size, 4),
                ],
            'decode': (size) => [
                  BitDecode(size, 6),
                  BitDecode(size, 5),
                  BitDecode(size, 4),
                ],
          },
          suiteHeader: 'Operation');
      // The engine does no table lookup or padding: not a like-for-like race.
      await measureSizes(
          'BitEncoder(8->6) vs specialized paths',
          {
            'encode': (size) => [
                  BitEncode(size, 6),
                  GenericAlphabetEncode(size),
                  SpecializedBase64Encode(size),
                ],
          },
          suiteHeader: 'Operation');
    });
