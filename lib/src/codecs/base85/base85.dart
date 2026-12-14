// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import '../../core/byte.dart';
import '../../core/chunked.dart';
import '../../core/codec.dart';
import 'base85_groups.dart' if (dart.library.io) 'base85_groups_io.dart';

// ignore: constant_identifier_names
const int __ = -1;

// ========================================================
// Base-85 Alphabets
// ========================================================

const _base85EncodingAscii85 = <int>[
  0x21, 0x22, 0x23, 0x24, 0x25, 0x26, 0x27, 0x28, //
  0x29, 0x2a, 0x2b, 0x2c, 0x2d, 0x2e, 0x2f, 0x30,
  0x31, 0x32, 0x33, 0x34, 0x35, 0x36, 0x37, 0x38,
  0x39, 0x3a, 0x3b, 0x3c, 0x3d, 0x3e, 0x3f, 0x40,
  0x41, 0x42, 0x43, 0x44, 0x45, 0x46, 0x47, 0x48,
  0x49, 0x4a, 0x4b, 0x4c, 0x4d, 0x4e, 0x4f, 0x50,
  0x51, 0x52, 0x53, 0x54, 0x55, 0x56, 0x57, 0x58,
  0x59, 0x5a, 0x5b, 0x5c, 0x5d, 0x5e, 0x5f, 0x60,
  0x61, 0x62, 0x63, 0x64, 0x65, 0x66, 0x67, 0x68,
  0x69, 0x6a, 0x6b, 0x6c, 0x6d, 0x6e, 0x6f, 0x70,
  0x71, 0x72, 0x73, 0x74, 0x75,
];
const _base85DecodingAscii85 = <int>[
  __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, //
  __, __, __, __, __, __, __, __, __, __, __, __, __, __, 00, 01, 02, 03, 04,
  05, 06, 07, 08, 09, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23,
  24, 25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 40, 41, 42,
  43, 44, 45, 46, 47, 48, 49, 50, 51, 52, 53, 54, 55, 56, 57, 58, 59, 60, 61,
  62, 63, 64, 65, 66, 67, 68, 69, 70, 71, 72, 73, 74, 75, 76, 77, 78, 79, 80,
  81, 82, 83, 84, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __,
];
const _base85EncodingZ85 = <int>[
  0x30, 0x31, 0x32, 0x33, 0x34, 0x35, 0x36, 0x37, //
  0x38, 0x39, 0x61, 0x62, 0x63, 0x64, 0x65, 0x66,
  0x67, 0x68, 0x69, 0x6a, 0x6b, 0x6c, 0x6d, 0x6e,
  0x6f, 0x70, 0x71, 0x72, 0x73, 0x74, 0x75, 0x76,
  0x77, 0x78, 0x79, 0x7a, 0x41, 0x42, 0x43, 0x44,
  0x45, 0x46, 0x47, 0x48, 0x49, 0x4a, 0x4b, 0x4c,
  0x4d, 0x4e, 0x4f, 0x50, 0x51, 0x52, 0x53, 0x54,
  0x55, 0x56, 0x57, 0x58, 0x59, 0x5a, 0x2e, 0x2d,
  0x3a, 0x2b, 0x3d, 0x5e, 0x21, 0x2f, 0x2a, 0x3f,
  0x26, 0x3c, 0x3e, 0x28, 0x29, 0x5b, 0x5d, 0x7b,
  0x7d, 0x40, 0x25, 0x24, 0x23,
];
const _base85DecodingZ85 = <int>[
  __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, //
  __, __, __, __, __, __, __, __, __, __, __, __, __, __, 68, __, 84, 83, 82,
  72, __, 75, 76, 70, 65, __, 63, 62, 69, 00, 01, 02, 03, 04, 05, 06, 07, 08,
  09, 64, __, 73, 66, 74, 71, 81, 36, 37, 38, 39, 40, 41, 42, 43, 44, 45, 46,
  47, 48, 49, 50, 51, 52, 53, 54, 55, 56, 57, 58, 59, 60, 61, 77, __, 78, 67,
  __, __, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26,
  27, 28, 29, 30, 31, 32, 33, 34, 35, 79, __, 80, __, __, __, __, __, __, __,
];
const _base85EncodingRfc1924 = <int>[
  0x30, 0x31, 0x32, 0x33, 0x34, 0x35, 0x36, 0x37, //
  0x38, 0x39, 0x41, 0x42, 0x43, 0x44, 0x45, 0x46,
  0x47, 0x48, 0x49, 0x4a, 0x4b, 0x4c, 0x4d, 0x4e,
  0x4f, 0x50, 0x51, 0x52, 0x53, 0x54, 0x55, 0x56,
  0x57, 0x58, 0x59, 0x5a, 0x61, 0x62, 0x63, 0x64,
  0x65, 0x66, 0x67, 0x68, 0x69, 0x6a, 0x6b, 0x6c,
  0x6d, 0x6e, 0x6f, 0x70, 0x71, 0x72, 0x73, 0x74,
  0x75, 0x76, 0x77, 0x78, 0x79, 0x7a, 0x21, 0x23,
  0x24, 0x25, 0x26, 0x28, 0x29, 0x2a, 0x2b, 0x2d,
  0x3b, 0x3c, 0x3d, 0x3e, 0x3f, 0x40, 0x5e, 0x5f,
  0x60, 0x7b, 0x7c, 0x7d, 0x7e,
];
const _base85DecodingRfc1924 = <int>[
  __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, //
  __, __, __, __, __, __, __, __, __, __, __, __, __, __, 62, __, 63, 64, 65,
  66, __, 67, 68, 69, 70, __, 71, __, __, 00, 01, 02, 03, 04, 05, 06, 07, 08,
  09, __, 72, 73, 74, 75, 76, 77, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20,
  21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, __, __, __, 78,
  79, 80, 36, 37, 38, 39, 40, 41, 42, 43, 44, 45, 46, 47, 48, 49, 50, 51, 52,
  53, 54, 55, 56, 57, 58, 59, 60, 61, 81, 82, 83, 84, __, __, __, __, __, __,
];

// ========================================================
// Base-85 Converters
// ========================================================

// The loops over whole groups, `encodeGroups` and `decodeGroups`, live in
// `base85_groups.dart` (web and wasm) and `base85_groups_io.dart` (VM). A
// group is a 32-bit number; shifts and `|` build and split it, and stay exact
// on the web, where they give unsigned 32-bit results. Typed-list stores keep
// the low 8 bits.

const int _z = 0x7a; // 'z', an all-zero group in Ascii85

// Ascii85 ignores the whitespace that PostScript and PDF wrap it with.
@pragma('vm:prefer-inline')
bool _isSpace(int x) => x == 0x20 || (x >= 0x09 && x <= 0x0d);

/// The sink of a chunked Ascii85 decoding.
///
/// Whitespace and `z` make the groups uneven, so the safe prefix is found by
/// counting digits. The `<~` is stripped once it is seen at the start, and
/// the last 2 characters other than whitespace are held back, as they may be
/// the closing `~>`.
class _Ascii85Sink extends ChunkedSink {
  bool _started = false;

  _Ascii85Sink(_Base85Decoder super.converter, super.sink);

  @override
  List<int> convert(List<int> data, int start, int end, bool last) {
    final decoder = converter as _Base85Decoder;
    return _started
        ? decoder._decode(data, start, end, false, last)
        : decoder.convert(data);
  }

  @override
  void add(Iterable<int> chunk) {
    final List<int> list = chunk is List<int> ? chunk : List<int>.of(chunk);
    // Whitespace between the characters is ignored, so more of it adds no
    // group, and the input held back stays held: keep it without copying
    // and scanning the held input again.
    if (_started && _allSpaces(list)) {
      extend(list);
      return;
    }
    final data = join(list);
    int i, x, c = 0, m = 0, n = data.length, s = 0, b, e = n;
    if (!_started) {
      while (s < n && _isSpace(data[s])) {
        s++;
      }
      if (s + 1 >= n) {
        // The leading whitespace is skipped: hold only what follows it.
        hold(data, s);
        return;
      }
      _started = true;
      if (data[s] == 0x3c && data[s + 1] == 0x7e) {
        s += 2; // <~
      }
    }
    while (e > s && m < 2) {
      if (!_isSpace(data[--e])) m++;
    }
    b = s;
    for (i = s; i < e; i++) {
      x = data[i];
      if (_isSpace(x)) continue;
      if (x == _z && c == 0) {
        b = i + 1;
      } else if (++c == 5) {
        c = 0;
        b = i + 1;
      }
    }
    if (b > s) {
      emit(convert(data, s, b, false));
    }
    hold(data, b);
  }

  // Whether every element of [list] is whitespace.
  @pragma('vm:prefer-inline')
  static bool _allSpaces(List<int> list) {
    for (int i = 0; i < list.length; i++) {
      if (!_isSpace(list[i])) return false;
    }
    return true;
  }
}

/// Writes each group of 4 bytes as 5 characters: the group read as a
/// big-endian 32-bit number, in radix 85, most significant digit first. A
/// final group of 1 to 3 bytes is padded with zeros, and only its first 2 to
/// 4 characters are written.
class _Base85Encoder extends ByteEncoder {
  final List<int> alphabet;

  /// Whether an all-zero group of 4 bytes is written as `z` (Ascii85).
  final bool zeroGroup;

  /// Whether the input must be whole groups of 4 bytes (Z85).
  final bool whole;

  const _Base85Encoder({
    required this.alphabet,
    this.zeroGroup = false,
    this.whole = false,
  }) : super(bits: 7);

  @override
  @pragma('vm:prefer-inline')
  Sink<Iterable<int>> startChunkedConversion(Sink<Iterable<int>> sink) =>
      ChunkedSink(this, sink, block: 4);

  /// Throws:
  /// - [FormatException] if the codec needs whole groups and the [input]
  ///   length is not a multiple of 4.
  @override
  Uint8List convert(List<int> input) {
    final table = alphabet;
    final int n = input.length, end = n - (n & 3), rest = n & 3;
    int i, v, q, d1, d2, d3, p;
    if (whole && rest != 0) {
      throw FormatException('Invalid length $n: not a multiple of 4');
    }
    // Sized as if no group were `z`, and trimmed at the end if one was:
    // cheaper than a counting pass over the input.
    final size = (end >>> 2) * 5 + (rest > 0 ? rest + 1 : 0);
    final out = Uint8List(size);
    p = encodeGroups(input, end, out, table, zeroGroup);
    if (rest > 0) {
      v = 0;
      for (i = end; i < end + 4; i++) {
        v = (v << 8) | (i < n ? input[i] & 0xFF : 0);
      }
      // The last digit is never written: a partial group has at most 4.
      q = v ~/ 85;
      v = q ~/ 85;
      d3 = q - v * 85;
      q = v ~/ 85;
      d2 = v - q * 85;
      v = q ~/ 85;
      d1 = q - v * 85;
      out[p++] = table[v];
      out[p++] = table[d1];
      if (rest > 1) out[p++] = table[d2];
      if (rest > 2) out[p++] = table[d3];
    }
    return p == size ? out : out.sublist(0, p);
  }
}

/// Reads each group of 5 characters as a big-endian 32-bit number in radix
/// 85, and writes its 4 bytes. A final group of 2 to 4 characters is padded
/// with the largest digit, and only its first 1 to 3 bytes are written.
class _Base85Decoder extends ByteDecoder {
  /// The digit value of each character code, or -1.
  final List<int> alphabet;

  /// Whether `z` is an all-zero group, whitespace is ignored, and the input
  /// may be wrapped in `<~` and `~>` (Ascii85).
  final bool ascii85;

  /// Whether the input must be whole groups of 5 characters (Z85).
  final bool whole;

  const _Base85Decoder({
    required this.alphabet,
    this.ascii85 = false,
    this.whole = false,
  }) : super(bits: 7);

  @override
  @pragma('vm:prefer-inline')
  Sink<Iterable<int>> startChunkedConversion(Sink<Iterable<int>> sink) =>
      ascii85 ? _Ascii85Sink(this, sink) : ChunkedSink(this, sink, block: 5);

  /// Throws:
  /// - [FormatException] if the [encoded] input contains a character outside
  ///   the alphabet, a group above 2^32 - 1, or a final group of 1 character
  ///   (or any partial group, if the codec needs whole groups).
  @override
  Uint8List convert(List<int> encoded) =>
      _decode(encoded, 0, encoded.length, ascii85, ascii85);

  @override
  Uint8List decode(String input) =>
      _decode(input.codeUnits, 0, input.length, ascii85, ascii85, input);

  // Decodes [encoded] from [s] to [e]. With Ascii85, [start] and [end] strip
  // a leading `<~` and a trailing `~>`. If [text] is given, [encoded] is its
  // code units, and whole groups are read from [text] directly.
  Uint8List _decode(
    List<int> encoded,
    int s,
    int e,
    bool start,
    bool end, [
    String? text,
  ]) {
    final table = alphabet;
    final int tlen = table.length;
    int i, k, x, d, v, g = 0, c, p = 0, size;

    if (ascii85) {
      while (s < e && _isSpace(encoded[s])) {
        s++;
      }
      while (e > s && _isSpace(encoded[e - 1])) {
        e--;
      }
      if (start && e - s >= 2 && encoded[s] == 0x3c && encoded[s + 1] == 0x7e) {
        s += 2; // <~
      }
      if (end &&
          e - s >= 2 &&
          encoded[e - 2] == 0x7e &&
          encoded[e - 1] == 0x3e) {
        e -= 2; // ~>
      }
    }

    // The output size follows from the length if there is no whitespace or
    // `z`. Ascii85 counts the rest of the input exactly when it meets the
    // first one, below. Characters are checked as they are decoded.
    c = (e - s) % 5;
    if (whole && c != 0) {
      throw FormatException('Invalid length');
    }
    size = (e - s) ~/ 5 * 4 + (c > 1 ? c - 1 : 0);
    bool counted = !ascii85;

    var out = Uint8List(size);
    v = 0;
    c = 0;
    for (i = s; i < e;) {
      // Fast path: whole groups of 5 digits.
      if (c == 0 && i + 5 <= e) {
        k = text == null
            ? decodeGroups(encoded, i, e, out, p, table)
            : decodeTextGroups(text, i, e, out, p, table);
        if (k != i) {
          p += (k - i) ~/ 5 * 4;
          i = k;
          continue;
        }
      }
      // One character: whitespace, `z`, an invalid character, or a group
      // split by whitespace or the end.
      x = encoded[i];
      if (ascii85 && (x == _z || _isSpace(x))) {
        if (!counted) {
          // The first whitespace or `z`: count the rest of the output, and
          // move what is written into a buffer of the exact size.
          counted = true;
          size = p;
          d = c;
          for (k = i; k < e; k++) {
            x = encoded[k];
            if (_isSpace(x)) continue;
            if (x == _z && d == 0) {
              size += 4;
            } else if (++d == 5) {
              size += 4;
              d = 0;
            }
          }
          if (d > 1) size += d - 1;
          final exact = Uint8List(size);
          for (k = 0; k < p; k++) {
            exact[k] = out[k];
          }
          out = exact;
          x = encoded[i];
        }
        if (x != _z) {
          i++; // whitespace
          continue;
        }
        if (c == 0) {
          p += 4; // already zero
          i++;
          continue;
        }
      }
      d = x < 0 || x >= tlen ? -1 : table[x];
      if (d < 0) {
        throw FormatException('Invalid character at $i');
      }
      if (c == 0) g = i;
      v = v * 85 + d;
      i++;
      if (++c == 5) {
        if (v > 0xFFFFFFFF) {
          throw FormatException('Invalid group at $g');
        }
        out[p] = v >>> 24;
        out[p + 1] = v >>> 16;
        out[p + 2] = v >>> 8;
        out[p + 3] = v;
        p += 4;
        v = 0;
        c = 0;
      }
    }
    if (c == 1) {
      throw FormatException('Invalid length');
    }
    if (c > 0) {
      for (i = c; i < 5; i++) {
        v = v * 85 + 84;
      }
      if (v > 0xFFFFFFFF) {
        throw FormatException('Invalid group at $g');
      }
      out[p++] = v >>> 24;
      if (c > 2) out[p++] = v >>> 16;
      if (c > 3) out[p] = v >>> 8;
    }
    return out;
  }
}

/// Writes exactly 16 bytes, like an IPv6 address, as one big-endian 128-bit
/// number in 20 characters of radix 85, as RFC 1924 describes.
class _Ipv6Encoder extends ByteEncoder {
  const _Ipv6Encoder() : super(bits: 7);

  /// Throws:
  /// - [FormatException] if the [input] is not 16 bytes long.
  @override
  Uint8List convert(List<int> input) {
    if (input.length != 16) {
      throw FormatException('Invalid length ${input.length}: not 16 bytes');
    }
    // Eight 16-bit limbs, most significant first: every value stays below
    // 2^23, so the shifts are exact on the web too.
    final limbs = Uint32List(8);
    int j, k, x, q, r;
    for (j = 0; j < 8; j++) {
      limbs[j] = ((input[j << 1] & 0xFF) << 8) | (input[(j << 1) + 1] & 0xFF);
    }
    final out = Uint8List(20);
    for (k = 19; k >= 0; k--) {
      r = 0;
      for (j = 0; j < 8; j++) {
        x = (r << 16) | limbs[j];
        q = x ~/ 85;
        limbs[j] = q;
        r = x - q * 85;
      }
      out[k] = _base85EncodingRfc1924[r];
    }
    return out;
  }
}

/// Reads exactly 20 characters as one big-endian 128-bit number in radix 85,
/// as RFC 1924 describes, and writes its 16 bytes.
class _Ipv6Decoder extends ByteDecoder {
  const _Ipv6Decoder() : super(bits: 7);

  /// Throws:
  /// - [FormatException] if the [encoded] input is not 20 characters long,
  ///   contains a character outside the alphabet, or is 2^128 or more.
  @override
  Uint8List convert(List<int> encoded) {
    const table = _base85DecodingRfc1924;
    if (encoded.length != 20) {
      throw FormatException('Invalid length ${encoded.length}: not 20');
    }
    final limbs = Uint32List(8);
    int i, j, x, d, carry;
    for (i = 0; i < 20; i++) {
      x = encoded[i];
      d = x < 0 || x >= table.length ? -1 : table[x];
      if (d < 0) {
        throw FormatException('Invalid character at $i');
      }
      carry = d;
      for (j = 7; j >= 0; j--) {
        x = limbs[j] * 85 + carry;
        carry = x >>> 16;
        limbs[j] = x & 0xFFFF;
      }
      if (carry != 0) {
        throw FormatException('Invalid value: above 128 bits');
      }
    }
    final out = Uint8List(16);
    for (j = 0; j < 8; j++) {
      out[j << 1] = limbs[j] >>> 8;
      out[(j << 1) + 1] = limbs[j];
    }
    return out;
  }
}

// ========================================================
// Base-85 Codec
// ========================================================

/// Encodes an 8-bit integer sequence as Base-85 characters, and decodes them
/// back.
///
/// Base-85 writes each group of 4 bytes as 5 characters, so its output is 25%
/// larger than its input, where Base-64's is 33% larger. The instances differ
/// in their alphabet and in how they handle zeros, partial groups and
/// whitespace: [standard] (Ascii85), [z85], and [git]. [ipv6] encodes one
/// 16-byte value instead of groups.
///
/// {@category Byte encodings}
final class Base85Codec extends IterableCodec {
  @override
  final ByteEncoder encoder;

  @override
  final ByteDecoder decoder;

  const Base85Codec._({
    required this.encoder,
    required this.decoder,
  });

  /// Codec instance to encode and decode 8-bit integer sequence to
  /// [Ascii85][wiki], the Adobe variant used by PostScript and PDF, with the
  /// 85 characters from `!` to `u`:
  /// ```
  /// !"#$%&'()*+,-./0123456789:;<=>?@ABCDEFGHIJKLMNOPQRSTUVWXYZ[\]^_`abcdefghijklmnopqrstu
  /// ```
  ///
  /// An all-zero group of 4 bytes is written as `z`, and a final partial
  /// group as 2 to 4 characters. The output has no `<~`/`~>` frame, like
  /// Python's `a85encode`; decoding accepts the frame, and ignores
  /// whitespace.
  ///
  /// [wiki]: https://en.wikipedia.org/wiki/Ascii85
  static const Base85Codec standard = Base85Codec._(
    encoder: _Base85Encoder(alphabet: _base85EncodingAscii85, zeroGroup: true),
    decoder: _Base85Decoder(alphabet: _base85DecodingAscii85, ascii85: true),
  );

  /// Codec instance to encode and decode 8-bit integer sequence to Z85, the
  /// ZeroMQ variant in [RFC 32][rfc32], whose characters are safe in source
  /// code and JSON strings:
  /// ```
  /// 0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ.-:+=^!/*?&<>()[]{}@%$#
  /// ```
  ///
  /// It encodes only whole groups: input whose length is not a multiple of 4
  /// bytes (or 5 characters, to decode) throws a [FormatException].
  ///
  /// [rfc32]: https://rfc.zeromq.org/spec/32/
  static const Base85Codec z85 = Base85Codec._(
    encoder: _Base85Encoder(alphabet: _base85EncodingZ85, whole: true),
    decoder: _Base85Decoder(alphabet: _base85DecodingZ85, whole: true),
  );

  /// Codec instance to encode and decode 8-bit integer sequence to Base-85
  /// with the [RFC 1924][rfc1924] alphabet in groups of 4 bytes, as git
  /// binary patches and Python's `b85encode` do:
  /// ```
  /// 0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz!#$%&()*+-;<=>?@^_`{|}~
  /// ```
  ///
  /// A final partial group is written as 2 to 4 characters, and there is no
  /// `z` shorthand.
  ///
  /// [rfc1924]: https://datatracker.ietf.org/doc/html/rfc1924
  static const Base85Codec git = Base85Codec._(
    encoder: _Base85Encoder(alphabet: _base85EncodingRfc1924),
    decoder: _Base85Decoder(alphabet: _base85DecodingRfc1924),
  );

  /// Codec instance to encode and decode exactly 16 bytes, like an IPv6
  /// address, as one 128-bit number in 20 characters, as
  /// [RFC 1924][rfc1924] describes, with the alphabet of [git].
  ///
  /// Input of another length throws a [FormatException].
  ///
  /// [rfc1924]: https://datatracker.ietf.org/doc/html/rfc1924
  static const Base85Codec ipv6 = Base85Codec._(
    encoder: _Ipv6Encoder(),
    decoder: _Ipv6Decoder(),
  );
}
