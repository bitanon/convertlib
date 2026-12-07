// Copyright (c) 2024, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import '../../core/codec.dart';
import '../../core/bit.dart';
import '../../core/chunked.dart';
import '../../typed_data.dart' show toUint8List;
import 'utf8_ascii.dart' if (dart.library.io) 'utf8_ascii_io.dart';

/*
  Char. number range  | UTF-8 octet sequence
  --------------------+------------------------------------
  0000 0000-0000 007F | 0xxxxxxx
  0000 0080-0000 07FF | 110xxxxx 10xxxxxx
  0000 0800-0000 FFFF | 1110xxxx 10xxxxxx 10xxxxxx
  0001 0000-0010 FFFF | 11110xxx 10xxxxxx 10xxxxxx 10xxxxxx
*/

// ========================================================
// UTF-8 Encoder and Decoder
// ========================================================

/// Encodes a sequence of Unicode code points into a UTF-8 octet sequence.
///
/// Each code point in `U+0000..U+10FFFF` is emitted as 1 to 4 octets, and any
/// UTF-16 surrogate pair in the input is combined into a single 4-octet
/// sequence. Based on [RFC-3629][rfc].
///
/// [rfc]: https://datatracker.ietf.org/doc/html/rfc3629
final class UTF8Encoder extends BitEncoder {
  /// Creates a new [UTF8Encoder] instance.
  const UTF8Encoder();

  @override
  int get source => 32;

  @override
  int get target => 8;

  /// Starts a chunked conversion that writes the UTF-8 octets of each chunk
  /// of code points to [sink].
  ///
  /// A UTF-16 high surrogate at the end of a chunk is held back until the
  /// next chunk, so a surrogate pair may be split between two chunks. The
  /// output is the same as [convert] of the whole input.
  @override
  @pragma('vm:prefer-inline')
  Sink<Iterable<int>> startChunkedConversion(Sink<Iterable<int>> sink) =>
      _UTF8EncoderSink(this, sink);

  @override
  @pragma('vm:prefer-inline')
  Uint8List convert(List<int> input) => _encode(input, input.length << 2);

  /// Encodes the UTF-16 code units of [input] into a UTF-8 octet sequence.
  //
  // Reads the string with `codeUnitAt` instead of sharing [_encode] through
  // `input.codeUnits`: a loop that sees both that view and plain lists runs
  // about 2x slower on the VM. ASCII goes into an exact-size buffer, which
  // grows on the first non-ASCII unit to 3 octets per remaining unit (a
  // surrogate pair is two units for four octets).
  Uint8List encode(String input) {
    int len = input.length, l, p = 0, x, y;
    var out = Uint8List(len);
    while (p < len) {
      x = input.codeUnitAt(p);
      if (x >= 0x80) break;
      out[p++] = x;
    }
    if (p == len) {
      return out;
    }
    var grown = Uint8List(p + (len - p) * 3);
    for (l = 0; l < p; l++) {
      grown[l] = out[l];
    }
    out = grown;
    while (p < len) {
      x = input.codeUnitAt(p);
      if (x < 0x80) {
        out[l++] = x;
        p++;
      } else if (x < 0x800) {
        out[l++] = 0xC0 | (x >>> 6);
        out[l++] = 0x80 | (x & 0x3F);
        p++;
      } else if (x < 0xD800 || x > 0xDFFF) {
        out[l++] = 0xE0 | (x >>> 12);
        out[l++] = 0x80 | ((x >>> 6) & 0x3F);
        out[l++] = 0x80 | (x & 0x3F);
        p++;
      } else {
        // A high surrogate followed by a low one is one 4-octet sequence.
        if (x > 0xDBFF) {
          throw FormatException('Unpaired low surrogate $x at $p');
        }
        if (p + 1 >= len) {
          throw FormatException('Unpaired high surrogate $x at $p');
        }
        y = input.codeUnitAt(p + 1);
        if (y < 0xDC00 || y > 0xDFFF) {
          throw FormatException('Invalid surrogate pair ($x, $y) at ${p + 1}');
        }
        x = 0x10000 + (((x - 0xD800) << 10) | (y - 0xDC00));
        out[l++] = 0xF0 | (x >>> 18);
        out[l++] = 0x80 | ((x >>> 12) & 0x3F);
        out[l++] = 0x80 | ((x >>> 6) & 0x3F);
        out[l++] = 0x80 | (x & 0x3F);
        p += 2;
      }
    }
    return l == out.length ? out : out.sublist(0, l);
  }

  // Encodes the code points in [input] into a buffer of [capacity] octets.
  static Uint8List _encode(List<int> input, int capacity) {
    int len = input.length;
    int l = 0, p = 0, x, y;
    var out = Uint8List(capacity);
    while (p < len) {
      x = input[p];
      // Case: negative code
      if (x < 0) {
        throw FormatException('Negative code $x at $p');
      }
      // Case: Exceeds range
      else if (x > 0x0010FFFF) {
        throw FormatException('Invalid code $x at $p');
      }
      // Case: 1-byte ASCII run
      else if (x <= 0x7F) {
        out[l++] = x;
        p++;
      }
      // Case: 2-byte
      else if (x <= 0x7FF) {
        out[l++] = 0xC0 | (x >>> 6);
        out[l++] = 0x80 | (x & 0x3F);
        p++;
      }
      // Case: 3-byte (rest of the Basic Multilingual Plane, sans surrogates)
      else if (x <= 0xFFFF && (x < 0xD800 || x > 0xDFFF)) {
        out[l++] = 0xE0 | (x >>> 12);
        out[l++] = 0x80 | ((x >>> 6) & 0x3F);
        out[l++] = 0x80 | (x & 0x3F);
        p++;
      }
      // Case: 4-byte, either a scalar in U+10000..U+10FFFF or a UTF-16
      // high surrogate combined with the following low surrogate into one.
      else {
        if (x <= 0xDBFF) {
          p++;
          if (p >= len) {
            throw FormatException('Unpaired high surrogate $x at ${p - 1}');
          }
          y = input[p];
          if (y < 0xDC00 || y > 0xDFFF) {
            throw FormatException('Invalid surrogate pair ($x, $y) at $p');
          }
          x = 0x10000 + (((x - 0xD800) << 10) | (y - 0xDC00));
        } else if (x <= 0xDFFF) {
          throw FormatException('Unpaired low surrogate $x at $p');
        }
        out[l++] = 0xF0 | (x >>> 18);
        out[l++] = 0x80 | ((x >>> 12) & 0x3F);
        out[l++] = 0x80 | ((x >>> 6) & 0x3F);
        out[l++] = 0x80 | (x & 0x3F);
        p++;
      }
    }

    if (l == out.length) {
      return out;
    }
    return out.sublist(0, l);
  }
}

/// Decodes a UTF-8 octet sequence back into a sequence of Unicode code points.
///
/// Each 1 to 4 octet UTF-8 sequence is decoded into a single code point in
/// `U+0000..U+10FFFF`. Based on [RFC-3629][rfc].
///
/// By default, ill-formed input throws a [FormatException]. With
/// [allowMalformed], input elements outside `0..255` are clipped to their low
/// 8 bits, and each ill-formed sequence is replaced by `U+FFFD`, one per
/// maximal subpart as in `dart:convert` ([Unicode, section 3.9][u39]).
///
/// [rfc]: https://datatracker.ietf.org/doc/html/rfc3629
/// [u39]: https://www.unicode.org/versions/Unicode15.0.0/ch03.pdf
final class UTF8Decoder extends BitDecoder {
  /// Whether ill-formed input is tolerated instead of rejected.
  ///
  /// If true, an input element outside `0..255` is clipped to its low 8 bits,
  /// and each maximal subpart of an ill-formed sequence decodes to `U+FFFD`.
  /// If false, both throw a [FormatException].
  final bool allowMalformed;

  /// Creates a new [UTF8Decoder] instance.
  ///
  /// Parameters:
  /// - [allowMalformed] tolerates ill-formed input instead of throwing.
  const UTF8Decoder({this.allowMalformed = false});

  @override
  int get source => 8;

  @override
  int get target => 32;

  /// Starts a chunked conversion that writes the code points of each chunk of
  /// UTF-8 octets to [sink].
  ///
  /// A sequence cut by the end of a chunk is held back until the next chunk.
  /// The output is the same as [convert] of the whole input, and so are the
  /// inputs that throw a [FormatException], though the position in the
  /// message counts from the start of a chunk instead of the input.
  @override
  @pragma('vm:prefer-inline')
  Sink<Iterable<int>> startChunkedConversion(Sink<Iterable<int>> sink) =>
      _UTF8DecoderSink(this, sink);

  // The loop in [_decode] accepts only well-formed sequences, testing each in
  // as few branches as possible:
  //
  // - Lead bytes are classified by range: 0xC2..0xDF starts 2 bytes,
  //   0xE0..0xEF 3 bytes, and 0xF0..0xF4 4 bytes. Every other non-ASCII byte
  //   (a continuation byte, 0xC0, 0xC1, or 0xF5..0xFF) is never a valid lead.
  // - `c ^ 0x80` is 0..0x3F exactly when `c` is a continuation byte
  //   0x80..0xBF, so OR-ing them tests all continuation bytes at once.
  // - Overlong forms, surrogates, and values above U+10FFFF are rejected by a
  //   range check on the decoded value.
  //
  // The loop runs while at least 4 bytes remain, so no sequence can run past
  // the end and no length checks are needed. [_tail] decodes the last bytes.
  // On anything else the loop stops: [_fail] reports the exact reason, or,
  // with [allowMalformed], `U+FFFD` replaces the bytes [_skip] counts.

  @override
  List<int> convert(List<int> encoded) {
    var bytes = _toBytes(encoded, allowMalformed);
    int len = bytes.length;
    var out = Uint32List(len);
    int n = _decode(bytes, 0, out, 0, false, allowMalformed);
    return n == len ? out : out.sublist(0, n);
  }

  /// Decodes a UTF-8 octet sequence in [encoded] directly to a [String].
  ///
  /// This is a faster equivalent of `String.fromCharCodes(convert(...))`
  /// that emits UTF-16 code units in a single pass. Unless [allowMalformed]
  /// is set, throws a [FormatException] if [encoded] is not a valid UTF-8
  /// octet sequence, including any element outside `0..255`.
  String decode(List<int> encoded) {
    int p, n;
    var bytes = _toBytes(encoded, allowMalformed);
    int len = bytes.length;

    // ASCII bytes are already UTF-16 code units: all-ASCII input becomes the
    // string directly, and a leading ASCII run is copied as is.
    p = asciiPrefix(bytes, len);
    if (p == len) {
      return String.fromCharCodes(bytes);
    }
    var out = Uint16List(len);
    for (n = 0; n < p; n++) {
      out[n] = bytes[n];
    }

    n = _decode(bytes, p, out, n, true, allowMalformed);
    return String.fromCharCodes(out, 0, n);
  }

  // Returns [input] as a [Uint8List], copying it if needed. An element
  // outside 0..255 is clipped to its low 8 bits if [clip] is true, as
  // `Uint8List.fromList` does, and throws otherwise.
  @pragma('vm:prefer-inline')
  static Uint8List _toBytes(List<int> input, bool clip) {
    if (input is Uint8List) {
      return input;
    }
    if (clip) {
      return toUint8List(input);
    }
    int i, x, n = input.length;
    var out = Uint8List(n);
    for (i = 0; i < n; i++) {
      x = input[i];
      if (x < 0 || x > 0xFF) {
        throw FormatException('Invalid byte $x at $i');
      }
      out[i] = x;
    }
    return out;
  }

  // Decodes [b] from [p] into [out] from [n], and returns the new length of
  // [out]. A code point above U+FFFF is written as one value, or as a UTF-16
  // surrogate pair if [utf16] is true. An ill-formed sequence becomes `U+FFFD`
  // if [lenient] is true, and throws a [FormatException] otherwise.
  //
  // Inlined so each caller gets a copy for its own typed [out] list, with the
  // constant [utf16] branch folded away.
  @pragma('vm:prefer-inline')
  static int _decode(
    Uint8List b,
    int p,
    List<int> out,
    int n,
    bool utf16,
    bool lenient,
  ) {
    int x, y, c1, c2, c3, end = b.length - 3;
    while (true) {
      while (p < end) {
        x = b[p];
        if (x < 0x80) {
          out[n++] = x;
          p++;
        } else if (x < 0xC2) {
          break;
        } else if (x < 0xE0) {
          c1 = b[p + 1];
          if ((c1 ^ 0x80) > 0x3F) break;
          out[n++] = ((x & 0x1F) << 6) | (c1 & 0x3F);
          p += 2;
        } else if (x < 0xF0) {
          c1 = b[p + 1];
          c2 = b[p + 2];
          if (((c1 ^ 0x80) | (c2 ^ 0x80)) > 0x3F) break;
          y = ((x & 0xF) << 12) | ((c1 & 0x3F) << 6) | (c2 & 0x3F);
          if (y < 0x800 || (y >= 0xD800 && y <= 0xDFFF)) break;
          out[n++] = y;
          p += 3;
        } else if (x < 0xF5) {
          c1 = b[p + 1];
          c2 = b[p + 2];
          c3 = b[p + 3];
          if (((c1 ^ 0x80) | (c2 ^ 0x80) | (c3 ^ 0x80)) > 0x3F) break;
          y = ((x & 0x7) << 18) |
              ((c1 & 0x3F) << 12) |
              ((c2 & 0x3F) << 6) |
              (c3 & 0x3F);
          if (y < 0x10000 || y > 0x10FFFF) break;
          if (utf16) {
            y -= 0x10000;
            out[n++] = 0xD800 | (y >>> 10);
            out[n++] = 0xDC00 | (y & 0x3FF);
          } else {
            out[n++] = y;
          }
          p += 4;
        } else {
          break;
        }
      }
      if (p >= end) {
        return _tail(b, p, out, n, lenient);
      }
      if (!lenient) _fail(b, p);
      out[n++] = 0xFFFD;
      p += _skip(b, p);
    }
  }

  // Decodes the last bytes of [b], from [p], into [out] from [n], and returns
  // the new length of [out]. Fewer than 4 bytes remain, so there is no 4-byte
  // sequence, and every value fits both a code point and a UTF-16 code unit.
  static int _tail(Uint8List b, int p, List<int> out, int n, bool lenient) {
    int x, y, k, len = b.length;
    while (p < len) {
      x = b[p];
      y = -1; // the decoded value, or -1 if ill-formed
      k = 1; // its length in bytes
      if (x < 0x80) {
        y = x;
      } else if (x >= 0xC2 && x < 0xE0 && p + 1 < len) {
        if ((b[p + 1] ^ 0x80) <= 0x3F) {
          y = ((x & 0x1F) << 6) | (b[p + 1] & 0x3F);
          k = 2;
        }
      } else if (x >= 0xE0 && x < 0xF0 && p + 2 < len) {
        if (((b[p + 1] ^ 0x80) | (b[p + 2] ^ 0x80)) <= 0x3F) {
          y = ((x & 0xF) << 12) | ((b[p + 1] & 0x3F) << 6) | (b[p + 2] & 0x3F);
          k = 3;
          if (y < 0x800 || (y >= 0xD800 && y <= 0xDFFF)) y = -1;
        }
      }
      if (y < 0) {
        if (!lenient) _fail(b, p);
        y = 0xFFFD;
        k = _skip(b, p);
      }
      out[n++] = y;
      p += k;
    }
    return n;
  }

  // Returns the length of the maximal subpart of the ill-formed sequence at
  // [p]: the longest prefix of a well-formed sequence, or 1 if there is none.
  // In lenient mode, it is replaced by a single `U+FFFD` (Unicode 15.0,
  // section 3.9, "U+FFFD Substitution of Maximal Subparts"). The allowed
  // range of the second byte rules out overlong forms, surrogates, and values
  // above U+10FFFF up front (Unicode 15.0, Table 3-7).
  static int _skip(Uint8List b, int p) {
    int x = b[p], i, k, z, lo = 0x80, hi = 0xBF;
    if (x < 0xC2 || x > 0xF4) return 1;
    k = x < 0xE0 ? 2 : (x < 0xF0 ? 3 : 4); // sequence length
    if (x == 0xE0) {
      lo = 0xA0;
    } else if (x == 0xED) {
      hi = 0x9F;
    } else if (x == 0xF0) {
      lo = 0x90;
    } else if (x == 0xF4) {
      hi = 0x8F;
    }
    for (i = 1; i < k && p + i < b.length; i++) {
      z = b[p + i];
      if (z < lo || z > hi) break;
      lo = 0x80;
      hi = 0xBF;
    }
    return i;
  }

  // Throws a [FormatException] describing the ill-formed sequence at [p],
  // where a decoding loop stopped. Kept out of the loops so they stay small.
  static Never _fail(Uint8List b, int p) {
    int x = b[p], i, k, z;
    if (x < 0xC0) {
      throw FormatException('Unexpected continuation byte $x at $p');
    } else if (x < 0xC2) {
      throw FormatException('Overlong 2-byte sequence at $p');
    } else if (x > 0xF7) {
      throw FormatException('Invalid lead byte $x at $p');
    } else if (x > 0xF4) {
      throw FormatException('Invalid 4-byte lead $x at $p');
    }
    k = x < 0xE0 ? 2 : (x < 0xF0 ? 3 : 4); // sequence length
    for (i = 1; i < k; i++) {
      if (p + i >= b.length) {
        throw FormatException('Insufficient input');
      }
      z = b[p + i];
      if ((z & 0xC0) != 0x80) {
        throw FormatException('Invalid continuation byte $z at ${p + i}');
      } else if (i == 1 && (x == 0xE0 && z < 0xA0 || x == 0xF0 && z < 0x90)) {
        // The second byte alone shows the value fits in fewer bytes.
        throw FormatException('Overlong $k-byte sequence at $p');
      }
    }
    // The sequence is complete, with valid continuation bytes, yet the loop
    // rejected it: a 3-byte one is a surrogate, a 4-byte one above U+10FFFF.
    // (A complete 2-byte sequence is always valid, so it never gets here.)
    if (k == 3) {
      z = ((x & 0xF) << 12) | ((b[p + 1] & 0x3F) << 6) | (b[p + 2] & 0x3F);
      throw FormatException('Invalid surrogate $z at $p');
    }
    throw FormatException('Above U+10FFFF at ${p + 3}');
  }
}

/// The sink of a chunked UTF-8 encoding, which holds back a high surrogate
/// at the end of a chunk.
class _UTF8EncoderSink extends ChunkedSink {
  _UTF8EncoderSink(super.converter, super.sink);

  @override
  @pragma('vm:prefer-inline')
  int split(List<int> data) {
    final n = data.length;
    if (n > 0 && data[n - 1] >= 0xD800 && data[n - 1] <= 0xDBFF) return n - 1;
    return n;
  }
}

/// The sink of a chunked UTF-8 decoding, which holds back a sequence cut by
/// the end of a chunk.
class _UTF8DecoderSink extends ChunkedSink {
  _UTF8DecoderSink(super.converter, super.sink);

  // A lead byte always starts a sequence, so the input splits before the last
  // one if its sequence runs past the end. A lenient decoder clips the input
  // to bytes, so the clipped value is tested.
  @override
  @pragma('vm:prefer-inline')
  int split(List<int> data) {
    int i, x, n = data.length;
    for (i = n - 1; i >= 0 && i >= n - 3; i--) {
      x = data[i] & 0xFF;
      if (x < 0x80) break;
      if (x < 0xC0) continue;
      if (x >= 0xC2 && x <= 0xF4) {
        if (i + (x < 0xE0 ? 2 : (x < 0xF0 ? 3 : 4)) > n) return i;
      }
      break;
    }
    return n;
  }
}

// ========================================================
// UTF-8 Codec
// ========================================================

/// Encodes UTF-16 code units into a UTF-8 octet sequence and decodes UTF-8
/// octets back into code points.
///
/// Based on [RFC-3629](https://datatracker.ietf.org/doc/html/rfc3629). See
/// [standard] for the codec instance.
final class UTF8Codec extends IterableCodec {
  @override
  final UTF8Encoder encoder;

  @override
  final UTF8Decoder decoder;

  const UTF8Codec._({
    required this.encoder,
    required this.decoder,
  });

  /// Codec instance to encode and decode UTF-8 character code units to 8-bit
  /// UTF-8 octet sequence.
  ///
  /// This implementation is based on [RFC-3629][rfc]
  ///
  /// [rfc]: https://datatracker.ietf.org/doc/html/rfc3629
  static const UTF8Codec standard = UTF8Codec._(
    encoder: UTF8Encoder(),
    decoder: UTF8Decoder(),
  );

  /// Codec instance like [standard], but its decoder tolerates ill-formed
  /// input instead of throwing a [FormatException].
  ///
  /// Input elements outside `0..255` are clipped to their low 8 bits, and each
  /// maximal subpart of an ill-formed sequence decodes to `U+FFFD`. See
  /// [UTF8Decoder.allowMalformed].
  static const UTF8Codec lenient = UTF8Codec._(
    encoder: UTF8Encoder(),
    decoder: UTF8Decoder(allowMalformed: true),
  );
}
