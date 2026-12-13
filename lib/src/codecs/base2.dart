// Copyright (c) 2023, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import '../core/byte.dart';
import '../core/chunked.dart';
import '../core/codec.dart';

const int _zero = 0x30;

extension on List<int> {
  @pragma('vm:prefer-inline')
  @pragma('vm:unsafe:no-bounds-checks')
  int dec(int p) {
    // In range: every caller passes an index below the length.
    int x = this[p] - _zero;
    if (x != 0 && x != 1) {
      throw FormatException('Invalid character ${this[p]} at $p');
    }
    return x;
  }
}

extension on String {
  // In range: every caller passes an index below the length.
  @pragma('vm:prefer-inline')
  @pragma('vm:unsafe:no-bounds-checks')
  int dec(int p) {
    final x = codeUnitAt(p) - _zero;
    if (x != 0 && x != 1) {
      throw FormatException('Invalid character ${codeUnitAt(p)} at $p');
    }
    return x;
  }
}

// ========================================================
// Base-2 Encoder & Decoder
// ========================================================

// Base-2 is really 1 bit per character, but `BitConverter` requires word sizes
// of 2 to 64, so the encoder and decoder declare 2. The value is never used:
// both override `convert` and handle one bit per character themselves.
class _Base2Encoder extends ByteEncoder {
  const _Base2Encoder() : super(bits: 2);

  @override
  @pragma('vm:prefer-inline')
  Sink<Iterable<int>> startChunkedConversion(Sink<Iterable<int>> sink) =>
      ChunkedSink(this, sink);

  @override
  @pragma('vm:unsafe:no-bounds-checks')
  Uint8List convert(List<int> input) {
    // In range: byte [i] is below [n] and writes its 8 characters at 8 * i.
    int i, p, x, n;
    n = input.length;
    var out = Uint8List(n << 3);

    for (i = p = 0; i < n; i++, p += 8) {
      x = input[i];
      out[p] = _zero + ((x >>> 7) & 1);
      out[p + 1] = _zero + ((x >>> 6) & 1);
      out[p + 2] = _zero + ((x >>> 5) & 1);
      out[p + 3] = _zero + ((x >>> 4) & 1);
      out[p + 4] = _zero + ((x >>> 3) & 1);
      out[p + 5] = _zero + ((x >>> 2) & 1);
      out[p + 6] = _zero + ((x >>> 1) & 1);
      out[p + 7] = _zero + ((x) & 1);
    }

    return out;
  }
}

class _Base2Decoder extends ByteDecoder {
  const _Base2Decoder() : super(bits: 2);

  // A partial byte comes first, which a stream cannot know until it ends,
  // so a stream rejects it.
  @override
  @pragma('vm:prefer-inline')
  Sink<Iterable<int>> startChunkedConversion(Sink<Iterable<int>> sink) =>
      ChunkedSink(
        this,
        sink,
        block: 8,
        partial: 'Invalid length: not a multiple of 8',
      );

  @override
  @pragma('vm:unsafe:no-bounds-checks')
  Uint8List convert(List<int> encoded) {
    // In range: [out] holds a byte per 8 characters and one for a partial
    // group, filled from the end; each 8 are read only while [n] is at least
    // 8, and the partial group is the first [n] characters.
    int i, p, n, x;

    n = encoded.length;
    p = (n + ((8 - (n & 7)) & 7)) >>> 3;
    var out = Uint8List(p);

    for (p--; n >= 8; n -= 8, p--) {
      out[p] = encoded.dec(n - 1) ^
          (encoded.dec(n - 2) << 1) ^
          (encoded.dec(n - 3) << 2) ^
          (encoded.dec(n - 4) << 3) ^
          (encoded.dec(n - 5) << 4) ^
          (encoded.dec(n - 6) << 5) ^
          (encoded.dec(n - 7) << 6) ^
          (encoded.dec(n - 8) << 7);
    }

    if (n > 0) {
      x = 0;
      for (i = n; i > 0; i--) {
        x = (x << 1) ^ encoded.dec(n - i);
      }
      out[p] = x;
    }

    return out;
  }

  /// [convert], reading the code units of the [String] directly.
  @override
  @pragma('vm:unsafe:no-bounds-checks')
  Uint8List decode(String input) {
    // In range: as in [convert], with [input] in place of [encoded].
    int i, p, n, x, x1, x2, x3, x4, x5, x6, x7;

    n = input.length;
    p = (n + ((8 - (n & 7)) & 7)) >>> 3;
    var out = Uint8List(p);

    // Each digit is 0 or 1 if no other bit is set; a code unit below `0`
    // goes negative, which sets them all. One test checks all 8 digits.
    for (p--; n >= 8; n -= 8, p--) {
      x = input.codeUnitAt(n - 1) - _zero;
      x1 = input.codeUnitAt(n - 2) - _zero;
      x2 = input.codeUnitAt(n - 3) - _zero;
      x3 = input.codeUnitAt(n - 4) - _zero;
      x4 = input.codeUnitAt(n - 5) - _zero;
      x5 = input.codeUnitAt(n - 6) - _zero;
      x6 = input.codeUnitAt(n - 7) - _zero;
      x7 = input.codeUnitAt(n - 8) - _zero;
      if (((x | x1 | x2 | x3 | x4 | x5 | x6 | x7) & ~1) != 0) {
        _invalid(input, n);
      }
      out[p] = x ^
          (x1 << 1) ^
          (x2 << 2) ^
          (x3 << 3) ^
          (x4 << 4) ^
          (x5 << 5) ^
          (x6 << 6) ^
          (x7 << 7);
    }

    if (n > 0) {
      x = 0;
      for (i = n; i > 0; i--) {
        x = (x << 1) ^ input.dec(n - i);
      }
      out[p] = x;
    }

    return out;
  }

  // Throws for the first invalid character of the 8 before [n], in the
  // order [convert] reads them: from the last.
  @pragma('vm:never-inline')
  static Never _invalid(String input, int n) {
    int i = n - 1;
    while (((input.codeUnitAt(i) - _zero) & ~1) == 0) {
      i--;
    }
    throw FormatException('Invalid character ${input.codeUnitAt(i)} at $i');
  }
}

// ========================================================
// Base-2 Codec
// ========================================================

/// Encodes and decodes 8-bit byte sequences as Base-2 (binary) text.
///
/// See [standard] for the only alphabet variant.
final class Base2Codec extends IterableCodec {
  @override
  final ByteEncoder encoder;

  @override
  final ByteDecoder decoder;

  const Base2Codec._({
    required this.encoder,
    required this.decoder,
  });

  /// Codec instance to encode and decode 8-bit integer sequence to 2-bit
  /// Base-2 or Binary character sequence using the alphabet:
  /// ```
  /// 01
  /// ```
  static const Base2Codec standard = Base2Codec._(
    encoder: _Base2Encoder(),
    decoder: _Base2Decoder(),
  );
}
