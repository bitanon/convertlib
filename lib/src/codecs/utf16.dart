// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import '../core/bit.dart';
import '../core/chunked.dart';
import '../core/codec.dart';

/*
  Code point range  | UTF-16 code units
  ------------------+-------------------------------------------
  U+0000..U+D7FF    | xxxxxxxx xxxxxxxx
  U+E000..U+FFFF    | xxxxxxxx xxxxxxxx
  U+10000..U+10FFFF | 110110yy yyyyyyyy 110111xx xxxxxxxx
                    | (yy..xx is the code point minus 0x10000)
*/

// ========================================================
// UTF-16 Encoder
// ========================================================

/// Encodes a sequence of Unicode code points into UTF-16 octets.
///
/// Each code point in `U+0000..U+10FFFF` is written as one 16-bit code unit,
/// or as a surrogate pair of two for a code point above U+FFFF, each in
/// [littleEndian] or big-endian byte order. A UTF-16 surrogate pair in the
/// input is written as it is. Based on [RFC-2781][rfc].
///
/// [rfc]: https://datatracker.ietf.org/doc/html/rfc2781
///
/// {@category Text encodings}
final class UTF16Encoder extends BitEncoder {
  /// Whether each code unit is written with its low byte first.
  final bool littleEndian;

  /// Whether the output starts with a byte order mark (U+FEFF).
  final bool bom;

  /// Creates a new [UTF16Encoder] instance.
  ///
  /// Parameters:
  /// - If [littleEndian] is true, each code unit is written with its low
  ///   byte first. Otherwise, its high byte is first.
  /// - If [bom] is true, the output starts with a byte order mark.
  const UTF16Encoder({this.littleEndian = false, this.bom = false});

  @override
  int get source => 32;

  @override
  int get target => 8;

  /// Starts a chunked conversion that writes the UTF-16 octets of each chunk
  /// of code points to [sink].
  ///
  /// A high surrogate at the end of a chunk is held back until the next
  /// chunk, so a surrogate pair may be split between two chunks, and the byte
  /// order mark, if any, is written once. The output is the same as
  /// [convert] of the whole input.
  @override
  @pragma('vm:prefer-inline')
  Sink<Iterable<int>> startChunkedConversion(Sink<Iterable<int>> sink) =>
      _UTF16EncoderSink(this, sink);

  /// Throws:
  /// - [FormatException] if the [input] has a value outside
  ///   `U+0000..U+10FFFF`, or a surrogate that is not part of a pair.
  @override
  @pragma('vm:prefer-inline')
  Uint8List convert(List<int> input) => _encode(input, bom, 4);

  /// Encodes the UTF-16 code units of [input] into UTF-16 octets.
  ///
  /// This is the same as [convert] of `input.codeUnits`.
  ///
  /// Throws:
  /// - [FormatException] if the [input] has a surrogate that is not part of
  ///   a pair.
  @pragma('vm:prefer-inline')
  Uint8List encode(String input) => _encode(input.codeUnits, bom, 2);

  // Encodes [input], after a byte order mark if [mark] is true, into a buffer
  // of [width] octets per element: 2 fits code units exactly, as a unit takes
  // 2 octets and a pair of units 4, and 4 fits any code points.
  //
  // In range: [out] holds the mark and [width] octets per element, which no
  // element exceeds (see above), and [lo] is read only below [len].
  @pragma('vm:unsafe:no-bounds-checks')
  Uint8List _encode(List<int> input, bool mark, int width) {
    final int len = input.length;
    // Shifted right by these, a code unit gives its first and second octet.
    final int s0 = littleEndian ? 0 : 8, s1 = 8 - s0;
    int i, p = 0, x, hi, lo;
    final out = Uint8List(width * len + (mark ? 2 : 0));
    if (mark) {
      out[p++] = 0xFEFF >>> s0;
      out[p++] = 0xFEFF >>> s1;
    }
    for (i = 0; i < len; i++) {
      x = input[i];
      if (x < 0 || x > 0x10FFFF) {
        throw FormatException('Invalid code at $i');
      }
      if (x >= 0xD800 && x <= 0xDFFF) {
        if (x > 0xDBFF) {
          throw FormatException('Unpaired low surrogate at $i');
        }
        if (i + 1 >= len) {
          throw FormatException('Unpaired high surrogate at $i');
        }
        lo = input[++i];
        if (lo < 0xDC00 || lo > 0xDFFF) {
          throw FormatException('Invalid surrogate pair at $i');
        }
        hi = x;
      } else if (x > 0xFFFF) {
        x -= 0x10000;
        hi = 0xD800 | (x >>> 10);
        lo = 0xDC00 | (x & 0x3FF);
      } else {
        out[p++] = x >>> s0;
        out[p++] = x >>> s1;
        continue;
      }
      out[p++] = hi >>> s0;
      out[p++] = hi >>> s1;
      out[p++] = lo >>> s0;
      out[p++] = lo >>> s1;
    }
    return p == out.length ? out : out.sublist(0, p);
  }
}

/// The sink of a chunked UTF-16 encoding. It holds back a high surrogate at
/// the end of a chunk, and writes the byte order mark once.
class _UTF16EncoderSink extends ChunkedSink {
  // Whether the byte order mark is still to be written.
  bool _mark;

  _UTF16EncoderSink(UTF16Encoder super.converter, super.sink)
      : _mark = converter.bom;

  @pragma('vm:prefer-inline')
  UTF16Encoder get _encoder => converter as UTF16Encoder;

  @override
  @pragma('vm:prefer-inline')
  int split(List<int> data) {
    final n = data.length;
    if (n > 0 && data[n - 1] >= 0xD800 && data[n - 1] <= 0xDBFF) return n - 1;
    return n;
  }

  @override
  @pragma('vm:prefer-inline')
  List<int> convert(List<int> data, int start, int end, bool last) {
    final mark = _mark;
    _mark = false;
    return _encoder._encode(data.sublist(start, end), mark, 4);
  }

  @override
  void close() {
    if (_mark) {
      // Nothing was written yet: the byte order mark comes before the
      // held-back input, or alone, as for an empty input.
      _mark = false;
      emit(_encoder._encode(const <int>[], true, 4));
    }
    super.close();
  }
}

// ========================================================
// UTF-16 Decoder
// ========================================================

// True only where integers are doubles: dart2js.
const bool _web = identical(0, 0.0);

// Whether [a] or [b] is outside `0..255`. On the web, `|` and `&` keep only
// the low 32 bits, so 0x100000041 would pass as 0x41: compare instead.
@pragma('vm:prefer-inline')
bool _notBytes(int a, int b) =>
    _web ? a < 0 || a > 0xFF || b < 0 || b > 0xFF : ((a | b) & ~0xFF) != 0;

/// Decodes UTF-16 octets back into a sequence of Unicode code points.
///
/// Each 16-bit code unit, in [littleEndian] or big-endian byte order, is a
/// code point, and each surrogate pair of two is the code point above U+FFFF
/// that it encodes. Based on [RFC-2781][rfc].
///
/// If [bom] is true, a byte order mark at the start chooses the byte order
/// (`FE FF` big-endian, `FF FE` little-endian) and is removed; without one,
/// [littleEndian] chooses it. If [bom] is false, a leading U+FEFF is decoded
/// like any other code point.
///
/// By default, malformed input throws a [FormatException]. With
/// [allowMalformed], an input element outside `0..255` is clipped to its low
/// 8 bits, and each surrogate that is not part of a pair, and an odd last
/// byte, decodes to `U+FFFD`.
///
/// [rfc]: https://datatracker.ietf.org/doc/html/rfc2781
///
/// {@category Text encodings}
final class UTF16Decoder extends BitDecoder {
  /// Whether each code unit has its low byte first, unless a byte order mark
  /// says otherwise.
  final bool littleEndian;

  /// Whether a byte order mark at the start chooses the byte order, and is
  /// removed.
  final bool bom;

  /// Whether malformed input is tolerated instead of rejected.
  ///
  /// If true, an input element outside `0..255` is clipped to its low 8
  /// bits, and each surrogate that is not part of a pair, and an odd last
  /// byte, decodes to `U+FFFD`. If false, these throw a [FormatException].
  final bool allowMalformed;

  /// Creates a new [UTF16Decoder] instance.
  ///
  /// Parameters:
  /// - If [littleEndian] is true, each code unit has its low byte first,
  ///   unless a byte order mark says otherwise.
  /// - If [bom] is true, a byte order mark at the start chooses the byte
  ///   order, and is removed.
  /// - [allowMalformed] tolerates malformed input instead of throwing.
  const UTF16Decoder({
    this.littleEndian = false,
    this.bom = false,
    this.allowMalformed = false,
  });

  @override
  int get source => 8;

  @override
  int get target => 32;

  /// Starts a chunked conversion that writes the code points of each chunk of
  /// UTF-16 octets to [sink].
  ///
  /// A code unit or surrogate pair cut by the end of a chunk is held back
  /// until the next chunk. The output is the same as [convert] of the whole
  /// input, and so are the inputs that throw a [FormatException], though the
  /// position in the message counts from the start of a chunk instead of the
  /// input.
  @override
  @pragma('vm:prefer-inline')
  Sink<Iterable<int>> startChunkedConversion(Sink<Iterable<int>> sink) =>
      _UTF16DecoderSink(this, sink);

  /// Throws:
  /// - [FormatException] if the [encoded] input has an odd length, a
  ///   surrogate that is not part of a pair, or a value outside `0..255`,
  ///   unless [allowMalformed] is true.
  @override
  @pragma('vm:prefer-inline')
  List<int> convert(List<int> encoded) {
    final order = bom ? _byteOrder(encoded) : 0;
    final le = order == 0 ? littleEndian : order < 0;
    return _decode(encoded, order == 0 ? 0 : 2, encoded.length, le);
  }

  /// Decodes UTF-16 octets in [encoded] directly to a [String].
  ///
  /// This is a faster equivalent of `String.fromCharCodes(convert(encoded))`
  /// that writes the UTF-16 code units of the string as they are.
  ///
  /// Throws:
  /// - [FormatException] as [convert] does.
  String decode(List<int> encoded) {
    final order = bom ? _byteOrder(encoded) : 0;
    final le = order == 0 ? littleEndian : order < 0;
    final start = order == 0 ? 0 : 2, end = encoded.length;
    final out = Uint16List(((end - start) >>> 1) + 1);
    final n = _decodeInto(encoded, start, end, le, out, true);
    return String.fromCharCodes(out, 0, n);
  }

  // Returns 1 if [encoded] starts with a big-endian byte order mark, -1 if
  // with a little-endian one, and 0 if with neither.
  @pragma('vm:prefer-inline')
  int _byteOrder(List<int> encoded) {
    if (encoded.length < 2) return 0;
    // Strict, the elements are compared whole: on the web, `& -1` would keep
    // only their low 32 bits.
    int b0 = encoded[0], b1 = encoded[1];
    if (allowMalformed) {
      b0 &= 0xFF;
      b1 &= 0xFF;
    }
    if (b0 == 0xFE && b1 == 0xFF) return 1;
    if (b0 == 0xFF && b1 == 0xFE) return -1;
    return 0;
  }

  // Decodes [encoded] from [start] to [end] with the byte order [le] into
  // code points.
  @pragma('vm:prefer-inline')
  List<int> _decode(List<int> encoded, int start, int end, bool le) {
    final out = Uint32List(((end - start) >>> 1) + 1);
    final n = _decodeInto(encoded, start, end, le, out, false);
    return n == out.length ? out : out.sublist(0, n);
  }

  // Decodes [encoded] from [start] to [end] with the byte order [le] into
  // [out], and returns the output length. A surrogate pair is written as one
  // code point, or as it is if [utf16] is true.
  //
  // Inlined so each caller gets a copy for its own typed [out] list, with the
  // constant [utf16] branch folded away. A byte list gets a copy per byte
  // order, from the call to itself with [bytes] true, which says that every
  // element is in `0..255`: it skips the range check, and reads the list
  // without interface calls (1.7-2.6x faster on the VM).
  //
  // In range: reads stay below [end], at most the length of [encoded]. Every
  // caller sizes [out] for (end - start) ~/ 2 + 1 values: each 2 octets
  // write at most one, a pair of units (4 octets) at most two, and an odd
  // last octet one.
  @pragma('vm:prefer-inline')
  @pragma('vm:unsafe:no-bounds-checks')
  int _decodeInto(
    List<int> encoded,
    int start,
    int end,
    bool le,
    List<int> out,
    bool utf16, [
    bool bytes = false,
  ]) {
    if (!bytes && encoded is Uint8List) {
      return le
          ? _decodeInto(encoded, start, end, true, out, utf16, true)
          : _decodeInto(encoded, start, end, false, out, utf16, true);
    }
    final lenient = allowMalformed;
    int i, p = 0, b0, b1, x, y;
    for (i = start; i + 1 < end; i += 2) {
      b0 = encoded[i];
      b1 = encoded[i + 1];
      if (!bytes && _notBytes(b0, b1)) {
        if (!lenient) {
          final at = _notBytes(b0, 0) ? i : i + 1;
          throw FormatException('Invalid byte at $at');
        }
        b0 &= 0xFF;
        b1 &= 0xFF;
      }
      x = le ? (b1 << 8) | b0 : (b0 << 8) | b1;
      if ((x & 0xF800) != 0xD800) {
        out[p++] = x;
        continue;
      }
      // a high surrogate followed by a low one is one code point
      if (x <= 0xDBFF && i + 3 < end) {
        b0 = encoded[i + 2] & 0xFF;
        b1 = encoded[i + 3] & 0xFF;
        y = le ? (b1 << 8) | b0 : (b0 << 8) | b1;
        if ((y & 0xFC00) == 0xDC00) {
          if (!bytes && !lenient && _notBytes(encoded[i + 2], encoded[i + 3])) {
            final at = _notBytes(encoded[i + 2], 0) ? i + 2 : i + 3;
            throw FormatException('Invalid byte at $at');
          }
          if (utf16) {
            out[p++] = x;
            out[p++] = y;
          } else {
            out[p++] = 0x10000 + (((x - 0xD800) << 10) | (y - 0xDC00));
          }
          i += 2;
          continue;
        }
      }
      if (!lenient) {
        throw FormatException(x <= 0xDBFF
            ? 'Unpaired high surrogate at $i'
            : 'Unpaired low surrogate at $i');
      }
      out[p++] = 0xFFFD;
      if (x <= 0xDBFF && i + 3 == end) {
        // A high surrogate and the odd last byte are one sequence cut by the
        // end, and one U+FFFD, as in the WHATWG Encoding Standard.
        i = end;
        break;
      }
    }
    if (i < end) {
      if (!lenient) {
        throw FormatException('Invalid length: odd number of bytes');
      }
      out[p++] = 0xFFFD;
    }
    return p;
  }
}

/// The sink of a chunked UTF-16 decoding. It reads the byte order mark at the
/// start, and holds back a code unit or surrogate pair cut by the end of a
/// chunk.
class _UTF16DecoderSink extends ChunkedSink {
  // The byte order once known: true for little-endian.
  bool? _le;

  _UTF16DecoderSink(UTF16Decoder super.converter, super.sink);

  UTF16Decoder get _decoder => converter as UTF16Decoder;

  @override
  void add(Iterable<int> chunk) {
    final data = join(chunk);
    int start = 0;
    bool? le = _le;
    if (le == null) {
      final decoder = _decoder;
      if (decoder.bom && data.length < 2) {
        // wait for the whole byte order mark
        hold(data, 0);
        return;
      }
      final order = decoder.bom ? decoder._byteOrder(data) : 0;
      if (order != 0) start = 2;
      le = order == 0 ? decoder.littleEndian : order < 0;
      _le = le;
    }
    int end = data.length - ((data.length - start) & 1);
    // hold back a high surrogate, which may start a pair
    if (end - start >= 2) {
      final b0 = data[end - 2] & 0xFF, b1 = data[end - 1] & 0xFF;
      final x = le ? (b1 << 8) | b0 : (b0 << 8) | b1;
      if (x >= 0xD800 && x <= 0xDBFF) end -= 2;
    }
    if (end > start) {
      emit(_decoder._decode(data, start, end, le));
    }
    hold(data, end > start ? end : start);
  }

  @override
  void close() {
    final data = join(const <int>[]);
    release();
    final le = _le;
    if (data.isNotEmpty) {
      emit(le == null
          ? _decoder.convert(data)
          : _decoder._decode(data, 0, data.length, le));
    }
    sink.close();
  }
}

// ========================================================
// UTF-16 Codec
// ========================================================

/// Encodes Unicode code points into UTF-16 octets and decodes them back.
///
/// Based on [RFC-2781](https://datatracker.ietf.org/doc/html/rfc2781). See
/// [bigEndian], [littleEndian] and [standard] for the codec instances, or
/// create one for any other combination of byte order, byte order mark and
/// malformed input handling.
///
/// {@category Text encodings}
final class UTF16Codec extends IterableCodec {
  // The options as bits: 4 little-endian, 2 byte order mark, 1 lenient. It
  // is the index of the decoder, and without bit 1, of the encoder.
  final int _flags;

  /// Creates a UTF-16 codec.
  ///
  /// Parameters:
  /// - If [littleEndian] is true, each code unit is written with its low byte
  ///   first, and read so unless a byte order mark says otherwise.
  /// - If [bom] is true, the encoder writes a byte order mark first, and the
  ///   decoder reads the byte order from one at the start and removes it.
  /// - If [allowMalformed] is true, the decoder writes `U+FFFD` for malformed
  ///   input instead of throwing. See [UTF16Decoder.allowMalformed].
  const UTF16Codec({
    bool littleEndian = false,
    bool bom = false,
    bool allowMalformed = false,
  }) : _flags =
            (littleEndian ? 4 : 0) | (bom ? 2 : 0) | (allowMalformed ? 1 : 0);

  static const _encoders = [
    UTF16Encoder(),
    UTF16Encoder(bom: true),
    UTF16Encoder(littleEndian: true),
    UTF16Encoder(littleEndian: true, bom: true),
  ];

  static const _decoders = [
    UTF16Decoder(),
    UTF16Decoder(allowMalformed: true),
    UTF16Decoder(bom: true),
    UTF16Decoder(bom: true, allowMalformed: true),
    UTF16Decoder(littleEndian: true),
    UTF16Decoder(littleEndian: true, allowMalformed: true),
    UTF16Decoder(littleEndian: true, bom: true),
    UTF16Decoder(littleEndian: true, bom: true, allowMalformed: true),
  ];

  @override
  UTF16Encoder get encoder => _encoders[_flags >>> 1];

  @override
  UTF16Decoder get decoder => _decoders[_flags];

  /// Codec instance for UTF-16BE: each code unit with its high byte first,
  /// and no byte order mark. A leading U+FEFF is decoded as it is.
  static const UTF16Codec bigEndian = UTF16Codec();

  /// Codec instance for UTF-16LE: each code unit with its low byte first,
  /// and no byte order mark. A leading U+FEFF is decoded as it is.
  static const UTF16Codec littleEndian = UTF16Codec(littleEndian: true);

  /// Codec instance for UTF-16 with a byte order mark, as Java's `UTF-16`
  /// charset writes it: the encoder writes the mark `FE FF`, then each code
  /// unit with its high byte first. The decoder reads the byte order from a
  /// mark at the start (`FE FF` or `FF FE`) and removes it, and reads
  /// big-endian without one, as [RFC-2781][rfc] says.
  ///
  /// [rfc]: https://datatracker.ietf.org/doc/html/rfc2781#section-4.3
  static const UTF16Codec standard = UTF16Codec(bom: true);
}
