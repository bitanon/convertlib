// Copyright (c) 2023, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import '../core/alphabet.dart';
import '../core/chunked.dart';
import '../core/codec.dart';

// ========================================================
// Base-64 Alphabets
// ========================================================

const int _padding = 0x3d;

// True only where integers are doubles: dart2js.
const bool _web = identical(0, 0.0);

// ignore: constant_identifier_names
const int __ = -1;

const _base64EncodingRfc4648 = [
  0x41, 0x42, 0x43, 0x44, 0x45, 0x46, 0x47, 0x48, //
  0x49, 0x4a, 0x4b, 0x4c, 0x4d, 0x4e, 0x4f, 0x50,
  0x51, 0x52, 0x53, 0x54, 0x55, 0x56, 0x57, 0x58,
  0x59, 0x5a, 0x61, 0x62, 0x63, 0x64, 0x65, 0x66,
  0x67, 0x68, 0x69, 0x6a, 0x6b, 0x6c, 0x6d, 0x6e,
  0x6f, 0x70, 0x71, 0x72, 0x73, 0x74, 0x75, 0x76,
  0x77, 0x78, 0x79, 0x7a, 0x30, 0x31, 0x32, 0x33,
  0x34, 0x35, 0x36, 0x37, 0x38, 0x39, 0x2b, 0x2f,
];
const _base64EncodingRfc4648UrlSafe = [
  0x41, 0x42, 0x43, 0x44, 0x45, 0x46, 0x47, 0x48, //
  0x49, 0x4a, 0x4b, 0x4c, 0x4d, 0x4e, 0x4f, 0x50,
  0x51, 0x52, 0x53, 0x54, 0x55, 0x56, 0x57, 0x58,
  0x59, 0x5a, 0x61, 0x62, 0x63, 0x64, 0x65, 0x66,
  0x67, 0x68, 0x69, 0x6a, 0x6b, 0x6c, 0x6d, 0x6e,
  0x6f, 0x70, 0x71, 0x72, 0x73, 0x74, 0x75, 0x76,
  0x77, 0x78, 0x79, 0x7a, 0x30, 0x31, 0x32, 0x33,
  0x34, 0x35, 0x36, 0x37, 0x38, 0x39, 0x2d, 0x5f,
];
const _base64DecodingRfc4648 = [
  __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, //
  __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __,
  __, __, __, __, __, 62, __, 62, __, 63, 52, 53, 54, 55, 56, 57, 58, 59, 60,
  61, __, __, __, __, __, __, __, 00, 01, 02, 03, 04, 05, 06, 07, 08, 09, 10,
  11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, __, __, __, __,
  63, __, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 40, 41, 42,
  43, 44, 45, 46, 47, 48, 49, 50, 51, __, __, __, __, __, __, __, __, __, __,
];

const _base64EncodingBcrypt = [
  0x2e, 0x2f, 0x41, 0x42, 0x43, 0x44, 0x45, 0x46, //
  0x47, 0x48, 0x49, 0x4a, 0x4b, 0x4c, 0x4d, 0x4e,
  0x4f, 0x50, 0x51, 0x52, 0x53, 0x54, 0x55, 0x56,
  0x57, 0x58, 0x59, 0x5a, 0x61, 0x62, 0x63, 0x64,
  0x65, 0x66, 0x67, 0x68, 0x69, 0x6a, 0x6b, 0x6c,
  0x6d, 0x6e, 0x6f, 0x70, 0x71, 0x72, 0x73, 0x74,
  0x75, 0x76, 0x77, 0x78, 0x79, 0x7a, 0x30, 0x31,
  0x32, 0x33, 0x34, 0x35, 0x36, 0x37, 0x38, 0x39,
];
const _base64DecodingBcrypt = [
  __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, //
  __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __,
  __, __, __, __, __, __, __, __, 00, 01, 54, 55, 56, 57, 58, 59, 60, 61, 62,
  63, __, __, __, __, __, __, __, 02, 03, 04, 05, 06, 07, 08, 09, 10, 11, 12,
  13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, __, __, __, __,
  __, __, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 40, 41, 42, 43, 44,
  45, 46, 47, 48, 49, 50, 51, 52, 53, __, __, __, __, __, __, __, __, __, __,
];

const _base64EncodingImap = <int>[
  0x41, 0x42, 0x43, 0x44, 0x45, 0x46, 0x47, 0x48, //
  0x49, 0x4a, 0x4b, 0x4c, 0x4d, 0x4e, 0x4f, 0x50,
  0x51, 0x52, 0x53, 0x54, 0x55, 0x56, 0x57, 0x58,
  0x59, 0x5a, 0x61, 0x62, 0x63, 0x64, 0x65, 0x66,
  0x67, 0x68, 0x69, 0x6a, 0x6b, 0x6c, 0x6d, 0x6e,
  0x6f, 0x70, 0x71, 0x72, 0x73, 0x74, 0x75, 0x76,
  0x77, 0x78, 0x79, 0x7a, 0x30, 0x31, 0x32, 0x33,
  0x34, 0x35, 0x36, 0x37, 0x38, 0x39, 0x2b, 0x2c,
];
const _base64DecodingImap = <int>[
  __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, //
  __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __,
  __, __, __, __, __, 62, 63, __, __, __, 52, 53, 54, 55, 56, 57, 58, 59, 60,
  61, __, __, __, __, __, __, __, 00, 01, 02, 03, 04, 05, 06, 07, 08, 09, 10,
  11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, __, __, __, __,
  __, __, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 40, 41, 42,
  43, 44, 45, 46, 47, 48, 49, 50, 51, __, __, __, __, __, __, __, __, __, __,
];

const _base64DecodingMime = <int>[
  __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, //
  __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __,
  __, __, __, __, __, 62, __, __, __, 63, 52, 53, 54, 55, 56, 57, 58, 59, 60,
  61, __, __, __, __, __, __, __, 00, 01, 02, 03, 04, 05, 06, 07, 08, 09, 10,
  11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, __, __, __, __,
  __, __, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 40, 41, 42,
  43, 44, 45, 46, 47, 48, 49, 50, 51, __, __, __, __, __, __, __, __, __, __,
];

// ========================================================
// Base-64 Encoder
// ========================================================

/// A specialized single-pass [AlphabetEncoder] for Base-64.
///
/// Processes the input 3 bytes at a time into 4 characters, writing directly
/// into a single correctly-sized (and, if applicable, padded) output buffer.
/// This avoids the multiple regroup/lookup/pad passes of the generic engine.
final class Base64Encoder extends AlphabetEncoder {
  /// Creates a new [Base64Encoder] instance.
  ///
  /// Parameters:
  /// - The [alphabet] maps each 6-bit word to its output character.
  /// - If [padding] is not null, the output is padded with it to a multiple of
  ///   4 characters.
  const Base64Encoder({
    required super.alphabet,
    super.padding,
  }) : super(bits: 6);

  @override
  @pragma('vm:unsafe:no-bounds-checks')
  Uint8List convert(List<int> input) {
    final table = alphabet;
    final pad = padding;
    int n = input.length;
    int full = n ~/ 3;
    int rem = n - full * 3;

    int outLen;
    if (pad != null) {
      outLen = (full + (rem == 0 ? 0 : 1)) << 2;
    } else {
      outLen = (full << 2) + (rem == 0 ? 0 : rem + 1);
    }
    var out = Uint8List(outLen);

    int i = 0, j = 0, b0, b1, b2;
    for (int g = 0; g < full; ++g) {
      b0 = input[i++] & 0xFF;
      b1 = input[i++] & 0xFF;
      b2 = input[i++] & 0xFF;
      out[j++] = table[b0 >>> 2];
      out[j++] = table[((b0 & 0x3) << 4) | (b1 >>> 4)];
      out[j++] = table[((b1 & 0xF) << 2) | (b2 >>> 6)];
      out[j++] = table[b2 & 0x3F];
    }

    if (rem == 1) {
      b0 = input[i] & 0xFF;
      out[j++] = table[b0 >>> 2];
      out[j++] = table[(b0 & 0x3) << 4];
      if (pad != null) {
        out[j++] = pad;
        out[j++] = pad;
      }
    } else if (rem == 2) {
      b0 = input[i] & 0xFF;
      b1 = input[i + 1] & 0xFF;
      out[j++] = table[b0 >>> 2];
      out[j++] = table[((b0 & 0x3) << 4) | (b1 >>> 4)];
      out[j++] = table[(b1 & 0xF) << 2];
      if (pad != null) {
        out[j++] = pad;
      }
    }

    return out;
  }
}

// ========================================================
// Base-64 Decoder
// ========================================================

/// A specialized [AlphabetDecoder] for Base-64.
///
/// Strips trailing padding once, then decodes complete 4-character groups into
/// 3 bytes with straight-line code, leaving only the final partial group to the
/// bit-accumulator. This keeps the hot path free of the generic decoder's
/// per-character inner loop and padding bookkeeping.
///
/// Every intermediate value stays within 8 bits, so it is safe on the
/// JavaScript platform.
final class Base64Decoder extends AlphabetDecoder {
  /// Creates a new [Base64Decoder] instance.
  ///
  /// Parameters:
  /// - The [alphabet] maps each input character to its 6-bit word.
  /// - If [padding] is not null, trailing occurrences of it are stripped before
  ///   decoding.
  const Base64Decoder({
    required super.alphabet,
    super.padding,
  }) : super(bits: 6);

  @override
  @pragma('vm:unsafe:no-bounds-checks')
  Uint8List convert(List<int> encoded) {
    int i, p = 0, n, l;
    int c0, c1, c2, c3;
    int len = encoded.length;

    // Strip trailing padding. A padding character anywhere else is invalid.
    if (padding != null) {
      while (len > 0 && encoded[len - 1] == padding) {
        len--;
      }
    }

    n = ((len << 2) + (len << 1)) >>> 3; // (6 * len) ~/ 8
    final out = Uint8List(n);

    // Fast path: complete 4-character groups into 3 bytes.
    for (i = l = 0; i + 4 <= len; i += 4, l += 3) {
      c0 = _validate(alphabet, encoded, i);
      c1 = _validate(alphabet, encoded, i + 1);
      c2 = _validate(alphabet, encoded, i + 2);
      c3 = _validate(alphabet, encoded, i + 3);
      out[l] = (c0 << 2) | (c1 >>> 4);
      out[l + 1] = ((c1 & 0xF) << 4) | (c2 >>> 2);
      out[l + 2] = ((c2 & 0x3) << 6) | c3;
    }

    // Tail: the last 1 to 3 characters, or the group the fast path stopped
    // at. Each character adds 6 bits to the [p] bits not yet written.
    if (i < len) {
      p = _validate(alphabet, encoded, i++);
    }
    if (i < len) {
      c1 = _validate(alphabet, encoded, i++);
      out[l] = (p << 2) | (c1 >>> 4);
      p = c1 & 0xF;
    }
    if (i < len) {
      c2 = _validate(alphabet, encoded, i++);
      out[l + 1] = (p << 4) | (c2 >>> 2);
      p = c2 & 0x3;
    }
    if (i < len) {
      throw FormatException('Invalid character ${encoded[i]} at $i');
    }

    // A non-zero partial word means the input was not a valid length.
    if (p > 0) {
      throw FormatException('Invalid length or non-zero trailing bits');
    }

    return out;
  }

  @pragma('vm:prefer-inline')
  @pragma('vm:unsafe:no-bounds-checks')
  static int _validate(List<int> table, List<int> input, int i) {
    final x = input[i];
    if (x < 0 || x >= table.length) {
      throw FormatException('Invalid character $x at $i');
    }
    int y = table[x];
    if (y == __) {
      throw FormatException('Invalid character $x at $i');
    }
    return y;
  }
}

// ========================================================
// Line-wrapped Base-64 (MIME, PEM)
// ========================================================

/// Writes padded Base-64 in lines of [lineLength] characters, separated by
/// [separator], with no separator after the last line.
final class _WrappedEncoder extends Base64Encoder {
  /// The number of characters in a line, a positive multiple of 4.
  final int lineLength;

  /// The character codes written between two lines.
  final List<int> separator;

  const _WrappedEncoder(this.lineLength, this.separator)
      : super(alphabet: _base64EncodingRfc4648, padding: _padding);

  @override
  @pragma('vm:prefer-inline')
  Sink<Iterable<int>> startChunkedConversion(Sink<Iterable<int>> sink) =>
      _WrappedSink(this, sink);

  @override
  @pragma('vm:unsafe:no-bounds-checks')
  Uint8List convert(List<int> input) {
    const table = _base64EncodingRfc4648;
    final int n = input.length;
    final int full = n ~/ 3;
    final int rem = n - full * 3;
    final int chars = (full + (rem == 0 ? 0 : 1)) << 2;
    if (chars == 0) {
      return Uint8List(0);
    }

    final sep = separator;
    final int ll = lineLength;
    final int sl = sep.length;
    final int lines = (chars + ll - 1) ~/ ll;
    final out = Uint8List(chars + (lines - 1) * sl);
    final int line = _web ? ll ~/ 4 : ll >>> 2;

    // One line of groups per pass, then the separator if more follows.
    bool whole;
    int i = 0, j = 0, g = 0, e, k, b0, b1, b2;
    while (g < full) {
      e = g + line;
      whole = e <= full;
      if (!whole) {
        e = full;
      }
      for (; g < e; ++g) {
        b0 = input[i] & 0xFF;
        b1 = input[i + 1] & 0xFF;
        b2 = input[i + 2] & 0xFF;
        i += 3;
        out[j] = table[b0 >>> 2];
        out[j + 1] = table[((b0 & 0x3) << 4) | (b1 >>> 4)];
        out[j + 2] = table[((b1 & 0xF) << 2) | (b2 >>> 6)];
        out[j + 3] = table[b2 & 0x3F];
        j += 4;
      }
      if (whole && (g < full || rem > 0)) {
        for (k = 0; k < sl; k++) {
          out[j++] = sep[k];
        }
      }
    }

    if (rem == 1) {
      b0 = input[i] & 0xFF;
      out[j] = table[b0 >>> 2];
      out[j + 1] = table[((b0 & 0x3) << 4)];
      out[j + 2] = _padding;
      out[j + 3] = _padding;
    }

    if (rem == 2) {
      b0 = input[i] & 0xFF;
      b1 = input[i + 1] & 0xFF;
      out[j] = table[b0 >>> 2];
      out[j + 1] = table[((b0 & 0x3) << 4) | (b1 >>> 4)];
      out[j + 2] = table[(b1 & 0xF) << 2];
      out[j + 3] = _padding;
    }

    return out;
  }
}

/// The sink of a chunked line-wrapped encoding. It converts whole lines, and
/// writes the separator between the outputs of two conversions.
class _WrappedSink extends ChunkedSink {
  final List<int> _separator;
  bool _started = false;

  // The input of the line in progress: the first [_held] bytes of [_line].
  // The encoder uses only the low 8 bits of each element, which is what a
  // byte buffer keeps.
  Uint8List _line = Uint8List(0);
  int _held = 0;

  _WrappedSink(_WrappedEncoder super.converter, super.sink)
      : _separator = converter.separator,
        super(block: converter.lineLength ~/ 4 * 3);

  // A chunk first completes the line in progress. Its whole lines after
  // that convert in place, and the rest is copied once into [_line], which
  // doubles as it fills: a long line sent in many small chunks then takes
  // time linear in its length, where joining copied the held bytes again
  // for every chunk.
  @override
  @pragma('vm:unsafe:no-bounds-checks')
  void add(Iterable<int> chunk) {
    final List<int> data = chunk is List<int> ? chunk : List<int>.of(chunk);
    final int n = data.length;
    int i = 0;
    if (_held > 0) {
      i = block - _held;
      if (i > n) i = n;
      _hold(data, 0, i);
      if (_held < block) return;
      _held = 0;
      emit(convert(_line, 0, block, false));
    }
    final int k = n - (n - i) % block;
    if (k > i) emit(convert(data, i, k, false));
    _hold(data, k, n);
  }

  // Adds the [data] from [start] to [end] to the line in progress.
  @pragma('vm:prefer-inline')
  @pragma('vm:unsafe:no-bounds-checks')
  void _hold(List<int> data, int start, int end) {
    final int m = _held + end - start;
    if (m > _line.length) {
      int size = _line.length * 2;
      if (size < m) size = m;
      if (size > block) size = block;
      final grown = Uint8List(size);
      grown.setRange(0, _held, _line);
      _line = grown;
    }
    _line.setRange(_held, m, data, start);
    _held = m;
  }

  @override
  void close() {
    if (_held > 0) {
      emit(convert(_line, 0, _held, true));
    }
    super.close();
  }

  @override
  @pragma('vm:prefer-inline')
  void emit(List<int> output) {
    if (output.isEmpty) return;
    if (_started && _separator.isNotEmpty) {
      sink.add(Uint8List.fromList(_separator));
    }
    _started = true;
    sink.add(output);
  }
}

/// Returns [encoded] without the characters that are neither in the RFC 4648
/// alphabet nor padding, which MIME decoding ignores. Returns [encoded]
/// itself if it has none.
@pragma('vm:unsafe:no-bounds-checks')
List<int> _stripMime(List<int> encoded) {
  const table = _base64DecodingMime;
  final int n = encoded.length, tlen = table.length;
  int i, x, m = 0;
  for (i = 0; i < n; i++) {
    x = encoded[i];
    if (x == _padding || (x >= 0 && x < tlen && table[x] >= 0)) {
      m++;
    }
  }
  if (m == n) {
    return encoded;
  }
  final out = Uint8List(m);
  for (i = m = 0; i < n; i++) {
    x = encoded[i];
    if (x == _padding || (x >= 0 && x < tlen && table[x] >= 0)) {
      out[m++] = x;
    }
  }
  return out;
}

/// Decodes Base-64 with the RFC 4648 alphabet, ignoring every other
/// character, as MIME does.
final class _MimeDecoder extends Base64Decoder {
  const _MimeDecoder()
      : super(alphabet: _base64DecodingMime, padding: _padding);

  @override
  @pragma('vm:prefer-inline')
  Sink<Iterable<int>> startChunkedConversion(Sink<Iterable<int>> sink) =>
      _MimeSink(this, sink);

  @override
  @pragma('vm:prefer-inline')
  Uint8List convert(List<int> encoded) => super.convert(_stripMime(encoded));
}

/// The sink of a chunked MIME decoding, which drops the ignored characters
/// from each chunk before it splits the input into groups.
class _MimeSink extends ChunkedSink {
  _MimeSink(_MimeDecoder super.converter, super.sink)
      : super(block: 4, padding: _padding);

  @override
  @pragma('vm:prefer-inline')
  void add(Iterable<int> chunk) =>
      super.add(_stripMime(chunk is List<int> ? chunk : List<int>.of(chunk)));
}

// ========================================================
// Base-64 Codec
// ========================================================

/// Encodes and decodes 8-bit byte sequences as Base-64 text.
///
/// Several alphabets are available as `static const` instances: [standard] and
/// [standardNoPadding] (RFC 4648), [urlSafe] and [urlSafeNoPadding],
/// [bcrypt], [imap] (RFC 3501), and the line-wrapped [mime] (RFC 2045) and
/// [pem] (RFC 7468). [Base64Codec.wrapped] makes other line-wrapped codecs.
final class Base64Codec extends IterableCodec {
  @override
  final Base64Encoder encoder;

  @override
  final Base64Decoder decoder;

  const Base64Codec._({
    required this.encoder,
    required this.decoder,
  });

  /// Creates a codec that encodes padded Base-64 with the alphabet described
  /// in [RFC-4648][rfc4648] in lines of [lineLength] characters, separated by
  /// [lineSeparator], and decodes it ignoring every character outside the
  /// alphabet, as [mime] does:
  /// ```
  /// ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/
  /// ```
  ///
  /// No separator is written after the last line.
  ///
  /// Parameters:
  /// - [lineLength] is the number of characters in a line, a positive
  ///   multiple of 4.
  /// - [lineSeparator] is written between two lines. It may only have ASCII
  ///   characters outside the alphabet, other than `=`.
  ///
  /// Throws:
  /// - [ArgumentError] if [lineLength] is not a positive multiple of 4, or
  ///   [lineSeparator] has a character it may not have.
  ///
  /// [rfc4648]: https://www.ietf.org/rfc/rfc4648.html
  factory Base64Codec.wrapped(
    int lineLength, {
    String lineSeparator = '\r\n',
  }) {
    const table = _base64DecodingMime;
    if (lineLength < 4 || lineLength & 3 != 0) {
      throw ArgumentError.value(
          lineLength, 'lineLength', 'must be a positive multiple of 4');
    }
    final separator = lineSeparator.codeUnits;
    for (final x in separator) {
      if (x > 0x7F || x == _padding || (x < table.length && table[x] >= 0)) {
        throw ArgumentError.value(lineSeparator, 'lineSeparator',
            'must have only ASCII characters outside the alphabet and "="');
      }
    }
    return Base64Codec._(
      encoder: _WrappedEncoder(lineLength, List<int>.unmodifiable(separator)),
      decoder: const _MimeDecoder(),
    );
  }

  /// Codec instance to encode and decode 8-bit integer sequence to 6-bit
  /// Base-64 character sequence using the alphabet described in
  /// [RFC-4648](https://www.ietf.org/rfc/rfc4648.html):
  /// ```
  /// ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/
  /// ```
  ///
  /// It is padded with `=`
  static const Base64Codec standard = Base64Codec._(
    encoder: Base64Encoder(
      padding: _padding,
      alphabet: _base64EncodingRfc4648,
    ),
    decoder: Base64Decoder(
      padding: _padding,
      alphabet: _base64DecodingRfc4648,
    ),
  );

  /// Codec instance to encode and decode 8-bit integer sequence to 6-bit
  /// Base-64 character sequence using the alphabet described in
  /// [RFC-4648](https://www.ietf.org/rfc/rfc4648.html):
  /// ```
  /// ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/
  /// ```
  ///
  /// It is not padded.
  static const Base64Codec standardNoPadding = Base64Codec._(
    encoder: Base64Encoder(
      alphabet: _base64EncodingRfc4648,
    ),
    decoder: Base64Decoder(
      alphabet: _base64DecodingRfc4648,
    ),
  );

  /// Codec instance to encode and decode 8-bit integer sequence to 6-bit
  /// Base-64 character sequence using the alphabet described in
  /// [RFC-4648](https://www.ietf.org/rfc/rfc4648.html) considering the
  /// URL and filename safety:
  /// ```
  /// ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_
  /// ```
  ///
  /// It is padded with `=`
  static const Base64Codec urlSafe = Base64Codec._(
    encoder: Base64Encoder(
      padding: _padding,
      alphabet: _base64EncodingRfc4648UrlSafe,
    ),
    decoder: Base64Decoder(
      padding: _padding,
      alphabet: _base64DecodingRfc4648,
    ),
  );

  /// Codec instance to encode and decode 8-bit integer sequence to 6-bit
  /// Base-64 character sequence using the alphabet described in
  /// [RFC-4648](https://www.ietf.org/rfc/rfc4648.html) considering the
  /// URL and filename safety:
  /// ```
  /// ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_
  /// ```
  ///
  /// It is not padded.
  static const Base64Codec urlSafeNoPadding = Base64Codec._(
    encoder: Base64Encoder(
      alphabet: _base64EncodingRfc4648UrlSafe,
    ),
    decoder: Base64Decoder(
      alphabet: _base64DecodingRfc4648,
    ),
  );

  /// Codec instance to encode and decode 8-bit integer sequence to 6-bit
  /// Base-64 character sequence using the alphabet described in
  /// [Bcrypt](https://en.wikipedia.org/wiki/Bcrypt#base64_encoding_alphabet):
  /// ```
  /// ./ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789
  /// ```
  ///
  /// It is not padded.
  static const Base64Codec bcrypt = Base64Codec._(
    encoder: Base64Encoder(
      alphabet: _base64EncodingBcrypt,
    ),
    decoder: Base64Decoder(
      alphabet: _base64DecodingBcrypt,
    ),
  );

  /// Codec instance to encode and decode 8-bit integer sequence to 6-bit
  /// Base-64 character sequence using the modified Base-64 alphabet of IMAP
  /// mailbox names, described in [RFC-3501][rfc], with `,` in place of `/`:
  /// ```
  /// ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+,
  /// ```
  ///
  /// This codec encodes only the Base-64 part. To encode a whole mailbox
  /// name, use `ImapUtf7Codec` (`toImapUtf7`), which also writes the text as
  /// UTF-16 code units in big-endian order, and the `&` and `-` that mark
  /// where each encoded run starts and ends.
  ///
  /// It is not padded.
  ///
  /// [rfc]: https://datatracker.ietf.org/doc/html/rfc3501#section-5.1.3
  static const Base64Codec imap = Base64Codec._(
    encoder: Base64Encoder(
      alphabet: _base64EncodingImap,
    ),
    decoder: Base64Decoder(
      alphabet: _base64DecodingImap,
    ),
  );

  /// Codec instance to encode and decode 8-bit integer sequence to 6-bit
  /// Base-64 character sequence for MIME, as described in [RFC-2045][rfc],
  /// using the alphabet described in [RFC-4648][rfc4648]:
  /// ```
  /// ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/
  /// ```
  ///
  /// It is padded with `=`, and written in lines of 76 characters separated
  /// by CRLF (`\r\n`), with no CRLF after the last line, as Java's
  /// `Base64.getMimeEncoder()` writes it.
  ///
  /// Decoding ignores every character outside the alphabet, such as line
  /// breaks and spaces, as RFC 2045 requires. This includes `-` and `_`,
  /// which [standard] decodes as the URL-safe alphabet.
  ///
  /// [rfc]: https://datatracker.ietf.org/doc/html/rfc2045#section-6.8
  /// [rfc4648]: https://www.ietf.org/rfc/rfc4648.html
  static const Base64Codec mime = Base64Codec._(
    encoder: _WrappedEncoder(76, [0x0d, 0x0a]),
    decoder: _MimeDecoder(),
  );

  /// Codec instance to encode and decode 8-bit integer sequence to 6-bit
  /// Base-64 character sequence for the body of a PEM block, as described in
  /// [RFC-7468][rfc], using the alphabet described in [RFC-4648][rfc4648]:
  /// ```
  /// ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/
  /// ```
  ///
  /// It is padded with `=`, and written in lines of 64 characters separated
  /// by LF (`\n`), with no LF after the last line.
  ///
  /// Decoding ignores every character outside the alphabet, as [mime] does.
  /// This codec does not write or read the `-----BEGIN` and `-----END` lines,
  /// so remove them before decoding: their letters are in the alphabet.
  ///
  /// [rfc]: https://datatracker.ietf.org/doc/html/rfc7468#section-2
  /// [rfc4648]: https://www.ietf.org/rfc/rfc4648.html
  static const Base64Codec pem = Base64Codec._(
    encoder: _WrappedEncoder(64, [0x0a]),
    decoder: _MimeDecoder(),
  );
}
