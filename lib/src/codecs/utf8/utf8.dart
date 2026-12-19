// Copyright (c) 2024, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:convert' as cvt;
import 'dart:typed_data';

import '../../../convertlib.dart';
import '../../core/chunked.dart';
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
///
/// {@category Text encodings}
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
  @pragma('vm:unsafe:no-bounds-checks')
  Uint8List convert(List<int> input) {
    // In range: [out] holds 4 octets per element, and none writes more: a
    // code point 1 to 4, a surrogate pair 4 for its two units, the second
    // read only below [len].
    int len = input.length;
    int l = 0, p = 0, x, y;
    var out = Uint8List(len << 2);
    while (p < len) {
      x = input[p];

      // Case: negative code
      if (x < 0) {
        throw FormatException('Negative code at $p');
      }

      // Case: Exceeds range
      else if (x > 0x0010FFFF) {
        throw FormatException('Invalid code at $p');
      }

      // Case: 1-byte ASCII run
      if (x <= 0x7F) {
        out[l++] = x;
        p++;
        continue;
      }

      // Case: 2-byte
      if (x <= 0x7FF) {
        out[l++] = 0xC0 | (x >>> 6);
        out[l++] = 0x80 | (x & 0x3F);
        p++;
        continue;
      }

      // Case: 3-byte (rest of the Basic Multilingual Plane, sans surrogates)
      if (x <= 0xFFFF && (x < 0xD800 || x > 0xDFFF)) {
        out[l++] = 0xE0 | (x >>> 12);
        out[l++] = 0x80 | ((x >>> 6) & 0x3F);
        out[l++] = 0x80 | (x & 0x3F);
        p++;
        continue;
      }

      // Case: 4-byte, either a scalar in U+10000..U+10FFFF or a UTF-16
      // high surrogate combined with the following low surrogate into one.
      if (x <= 0xDBFF) {
        p++;
        if (p >= len) {
          throw FormatException('Unpaired high surrogate at ${p - 1}');
        }
        y = input[p];
        if (y < 0xDC00 || y > 0xDFFF) {
          throw FormatException('Invalid surrogate pair at $p');
        }
        x = 0x10000 + (((x - 0xD800) << 10) | (y - 0xDC00));
      } else if (x <= 0xDFFF) {
        throw FormatException('Unpaired low surrogate at $p');
      }
      out[l++] = 0xF0 | (x >>> 18);
      out[l++] = 0x80 | ((x >>> 12) & 0x3F);
      out[l++] = 0x80 | ((x >>> 6) & 0x3F);
      out[l++] = 0x80 | (x & 0x3F);
      p++;
    }

    return l == out.length ? out : out.sublist(0, l);
  }

  /// Encodes the UTF-16 code units of [input] into a UTF-8 octet sequence.
  //
  // Reads the string with `codeUnitAt` instead of sharing [_encode] through
  // `input.codeUnits`: a loop that sees both that view and plain lists runs
  // about 2x slower on the VM. ASCII goes into an exact-size buffer, which
  // grows on the first non-ASCII unit to 3 octets per remaining unit (a
  // surrogate pair is two units for four octets).
  @pragma('vm:unsafe:no-bounds-checks')
  Uint8List encode(String input) {
    // In range: [out] holds the ASCII prefix a byte per unit, then 3 per
    // unit left, and none writes more: a unit 1 to 3, a surrogate pair 4 for
    // its two units, the second read only below [len].
    int l, p = 0, x, y;

    final len = input.length;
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
        continue;
      }
      if (x < 0x800) {
        out[l++] = 0xC0 | (x >>> 6);
        out[l++] = 0x80 | (x & 0x3F);
        p++;
        continue;
      }

      if (x < 0xD800 || x > 0xDFFF) {
        out[l++] = 0xE0 | (x >>> 12);
        out[l++] = 0x80 | ((x >>> 6) & 0x3F);
        out[l++] = 0x80 | (x & 0x3F);
        p++;
        continue;
      }

      // A high surrogate followed by a low one is one 4-octet sequence.
      if (x > 0xDBFF) {
        throw FormatException('Unpaired low surrogate at $p');
      }
      if (p + 1 >= len) {
        throw FormatException('Unpaired high surrogate at $p');
      }
      y = input.codeUnitAt(p + 1);
      if (y < 0xDC00 || y > 0xDFFF) {
        throw FormatException('Invalid surrogate pair at ${p + 1}');
      }
      x = 0x10000 + (((x - 0xD800) << 10) | (y - 0xDC00));
      out[l++] = 0xF0 | (x >>> 18);
      out[l++] = 0x80 | ((x >>> 12) & 0x3F);
      out[l++] = 0x80 | ((x >>> 6) & 0x3F);
      out[l++] = 0x80 | (x & 0x3F);
      p += 2;
    }

    return l == out.length ? out : out.sublist(0, l);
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
///
/// {@category Text encodings}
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
  // - A non-ASCII byte below 0xE0 is taken as a 2-byte lead, below 0xF0 as a
  //   3-byte lead, and any other as a 4-byte lead. A 2-byte lead must be at
  //   least 0xC2 (below is a continuation byte or overlong), and `x - 0xF0`
  //   makes 0xF5..0xFF decode above U+10FFFF.
  // - `c ^ 0x80` is 0..0x3F exactly when `c` is a continuation byte
  //   0x80..0xBF, so OR-ing them tests all continuation bytes at once.
  // - Overlong forms, surrogates (`(y & 0xF800) == 0xD800`), and values
  //   above U+10FFFF (`(y - 0x10000) >>> 20 != 0`) are rejected by a range
  //   check on the decoded value.
  //
  // - A run of 2-byte or 3-byte sequences stays in its own inner loop, which
  //   tests only that the next lead is of the same kind.
  //
  // The loop runs while at least 4 bytes remain, so no sequence can run past
  // the end and no length checks are needed. [_tail] decodes the last bytes.
  // On anything else the loop stops: [_fail] reports the exact reason, or,
  // with [allowMalformed], `U+FFFD` replaces the bytes [_skip] counts.
  //
  // Bounds checks are off in the decoding functions. Every index is in range:
  // input reads are below `p + 4 <= b.length` in the loop and tested against
  // the length in [_tail], and each step writes at most as many values as it
  // reads bytes, so `n <= p < b.length` and `out`, of length `b.length`,
  // always has room.

  @override
  List<int> convert(List<int> encoded) {
    var bytes = asUint8List(encoded, clip: allowMalformed);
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
  @pragma('vm:unsafe:no-bounds-checks')
  String decode(List<int> encoded) {
    int p, n, x, c;
    final bytes = asUint8List(encoded, clip: allowMalformed);
    final len = bytes.length;

    // A string from a [Uint16List] costs a fixed ~100 ns and a scan of every
    // unit, which `dart:convert` avoids: below [_short] bytes it is faster.
    // All-ASCII input too, before the scan below: the scan and a string from
    // the bytes took 27 ns at 32 bytes, `dart:convert` 21 ns. Its output is
    // the same, except that it strips a leading byte order mark (EF BB BF),
    // which this decoder keeps as U+FEFF: such input skips it. On an error,
    // the code below gives the message.
    if (len < _short && !_startsWithBom(bytes, len)) {
      try {
        // The decoder itself, not `utf8.decode`: that is one more call,
        // never inlined, and it parses a named argument.
        return (allowMalformed ? _dartLenient : _dartStrict).convert(bytes);
      } on FormatException {
        // Rejected: decode again below to throw the exact error.
      }
    }

    // ASCII bytes are already UTF-16 code units: all-ASCII input becomes the
    // string directly.
    p = asciiPrefix(bytes, len);
    if (p == len) {
      return String.fromCharCodes(bytes);
    }

    // Latin-1 text (code points up to U+00FF: ASCII and the leads 0xC2 and
    // 0xC3) is kept one byte per unit, as long as it lasts: a string from a
    // [Uint8List] is a plain copy, about 50x faster than from a [Uint16List].
    Uint16List out;
    n = p;
    if ((bytes[p] & 0xFE) == 0xC2) {
      final one = Uint8List(len)..setRange(0, p, bytes);
      while (p < len) {
        x = bytes[p];
        if (x < 0x80) {
          one[n++] = x;
          p++;
        } else if ((x & 0xFE) == 0xC2 &&
            p + 1 < len &&
            ((c = bytes[p + 1]) ^ 0x80) <= 0x3F) {
          one[n++] = ((x & 0x1F) << 6) | (c & 0x3F);
          p += 2;
        } else {
          break;
        }
      }
      if (p == len) {
        return String.fromCharCodes(one, 0, n);
      }
      out = Uint16List(len)..setRange(0, n, one);
    } else {
      out = Uint16List(len)..setRange(0, p, bytes);
    }

    n = _decode(bytes, p, out, n, true, allowMalformed);
    return String.fromCharCodes(out, 0, n);
  }

  // Inputs shorter than this many bytes are decoded to a string by
  // `dart:convert`: measured faster up to about 128 bytes of CJK, 250 bytes
  // of Cyrillic or mixed text, and beyond that for ASCII.
  static const int _short = 128;

  // The `dart:convert` decoders that short input goes to.
  static const _dartStrict = cvt.Utf8Decoder();
  static const _dartLenient = cvt.Utf8Decoder(allowMalformed: true);

  // Whether [b], of length [len], starts with the byte order mark EF BB BF.
  @pragma('vm:prefer-inline')
  static bool _startsWithBom(Uint8List b, int len) =>
      len >= 3 && b[0] == 0xEF && b[1] == 0xBB && b[2] == 0xBF;

  // Decodes [b] from [p] into [out] from [n], and returns the new length of
  // [out]. A code point above U+FFFF is written as one value, or as a UTF-16
  // surrogate pair if [utf16] is true. An ill-formed sequence becomes `U+FFFD`
  // if [lenient] is true, and throws a [FormatException] otherwise.
  //
  // Inlined so each caller gets a copy for its own typed [out] list, with the
  // constant [utf16] branch folded away.
  @pragma('vm:prefer-inline')
  @pragma('vm:unsafe:no-bounds-checks')
  static int _decode(
    Uint8List b,
    int p,
    List<int> out,
    int n,
    bool utf16,
    bool lenient,
  ) {
    int x, y, c1, c2, c3;
    final end = b.length - 3;
    while (true) {
      fast:
      while (p < end) {
        x = b[p];
        if (x < 0x80) {
          out[n++] = x;
          p++;
        } else if (x < 0xE0) {
          while (true) {
            c1 = b[p + 1];
            if (x < 0xC2 || (c1 ^ 0x80) > 0x3F) break fast;
            out[n++] = ((x & 0x1F) << 6) | (c1 & 0x3F);
            p += 2;
            if (p >= end) break;
            x = b[p];
            if (x < 0x80 || x >= 0xE0) break;
          }
        } else if (x < 0xF0) {
          while (true) {
            c1 = b[p + 1];
            c2 = b[p + 2];
            y = ((x & 0xF) << 12) | ((c1 & 0x3F) << 6) | (c2 & 0x3F);
            if (((c1 ^ 0x80) | (c2 ^ 0x80)) > 0x3F ||
                y < 0x800 ||
                (y & 0xF800) == 0xD800) {
              break fast;
            }
            out[n++] = y;
            p += 3;
            if (p >= end) break;
            x = b[p];
            if (x < 0xE0 || x >= 0xF0) break;
          }
        } else {
          c1 = b[p + 1];
          c2 = b[p + 2];
          c3 = b[p + 3];
          // The code point minus 0x10000: 0..0xFFFFF when valid.
          y = (((x - 0xF0) << 18) |
                  ((c1 & 0x3F) << 12) |
                  ((c2 & 0x3F) << 6) |
                  (c3 & 0x3F)) -
              0x10000;
          if (((c1 ^ 0x80) | (c2 ^ 0x80) | (c3 ^ 0x80)) > 0x3F ||
              (y >>> 20) != 0) {
            break;
          }
          if (utf16) {
            out[n++] = 0xD800 | (y >>> 10);
            out[n++] = 0xDC00 | (y & 0x3FF);
          } else {
            out[n++] = y + 0x10000;
          }
          p += 4;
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
  @pragma('vm:unsafe:no-bounds-checks')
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
  @pragma('vm:unsafe:no-bounds-checks')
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
      throw FormatException('Unexpected continuation byte at $p');
    } else if (x < 0xC2) {
      throw FormatException('Overlong 2-byte sequence at $p');
    } else if (x > 0xF7) {
      throw FormatException('Invalid lead byte at $p');
    } else if (x > 0xF4) {
      throw FormatException('Invalid 4-byte lead at $p');
    }
    k = x < 0xE0 ? 2 : (x < 0xF0 ? 3 : 4); // sequence length
    for (i = 1; i < k; i++) {
      if (p + i >= b.length) {
        throw FormatException('Insufficient input');
      }
      z = b[p + i];
      if ((z & 0xC0) != 0x80) {
        throw FormatException('Invalid continuation byte at ${p + i}');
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
      throw FormatException('Invalid surrogate at $p');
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
///
/// {@category Text encodings}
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
