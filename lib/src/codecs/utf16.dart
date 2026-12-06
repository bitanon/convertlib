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
  Sink<Iterable<int>> startChunkedConversion(Sink<Iterable<int>> sink) =>
      _UTF16EncoderSink(this, sink);

  /// Throws:
  /// - [FormatException] if the [input] has a value outside
  ///   `U+0000..U+10FFFF`, or a surrogate that is not part of a pair.
  @override
  Uint8List convert(List<int> input) => _encode(input, bom, 4);

  /// Encodes the UTF-16 code units of [input] into UTF-16 octets.
  ///
  /// This is the same as [convert] of `input.codeUnits`.
  ///
  /// Throws:
  /// - [FormatException] if the [input] has a surrogate that is not part of
  ///   a pair.
  Uint8List encode(String input) => _encode(input.codeUnits, bom, 2);

  // Encodes [input], after a byte order mark if [mark] is true, into a buffer
  // of [width] octets per element: 2 fits code units exactly, as a unit takes
  // 2 octets and a pair of units 4, and 4 fits any code points.
  Uint8List _encode(List<int> input, bool mark, int width) {
    final int len = input.length;
    final le = littleEndian;
    int i, p = 0, x, y, hi, lo;
    final out = Uint8List(width * len + (mark ? 2 : 0));
    if (mark) {
      out[0] = le ? 0xFF : 0xFE;
      out[1] = le ? 0xFE : 0xFF;
      p = 2;
    }
    for (i = 0; i < len; i++) {
      x = input[i];
      if (x < 0 || x > 0x10FFFF) {
        throw FormatException('Invalid code $x at $i');
      }
      if (x >= 0xD800 && x <= 0xDFFF) {
        if (x > 0xDBFF) {
          throw FormatException('Unpaired low surrogate $x at $i');
        }
        if (i + 1 >= len) {
          throw FormatException('Unpaired high surrogate $x at $i');
        }
        y = input[i + 1];
        if (y < 0xDC00 || y > 0xDFFF) {
          throw FormatException('Invalid surrogate pair ($x, $y) at ${i + 1}');
        }
        hi = x;
        lo = y;
        i++;
      } else if (x > 0xFFFF) {
        x -= 0x10000;
        hi = 0xD800 | (x >>> 10);
        lo = 0xDC00 | (x & 0x3FF);
      } else {
        if (le) {
          out[p++] = x;
          out[p++] = x >>> 8;
        } else {
          out[p++] = x >>> 8;
          out[p++] = x;
        }
        continue;
      }
      if (le) {
        out[p++] = hi;
        out[p++] = hi >>> 8;
        out[p++] = lo;
        out[p++] = lo >>> 8;
      } else {
        out[p++] = hi >>> 8;
        out[p++] = hi;
        out[p++] = lo >>> 8;
        out[p++] = lo;
      }
    }
    return p == out.length ? out : out.sublist(0, p);
  }
}

/// The sink of a chunked UTF-16 encoding. It holds back a high surrogate at
/// the end of a chunk, and writes the byte order mark once.
class _UTF16EncoderSink extends ChunkedSink {
  bool _marked = false;

  _UTF16EncoderSink(UTF16Encoder super.converter, super.sink);

  @override
  int split(List<int> data) {
    final n = data.length;
    if (n > 0 && data[n - 1] >= 0xD800 && data[n - 1] <= 0xDBFF) return n - 1;
    return n;
  }

  @override
  List<int> convert(List<int> data, int start, int end, bool last) {
    final encoder = converter as UTF16Encoder;
    final mark = encoder.bom && !_marked;
    _marked = true;
    return encoder._encode(data.sublist(start, end), mark, 4);
  }

  @override
  void close() {
    final encoder = converter as UTF16Encoder;
    if (encoder.bom && !_marked) {
      // Nothing was written yet: the byte order mark comes before the
      // held-back input, or alone, as for an empty input.
      _marked = true;
      emit(encoder._encode(const <int>[], true, 4));
    }
    super.close();
  }
}

// ========================================================
// UTF-16 Decoder
// ========================================================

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
  Sink<Iterable<int>> startChunkedConversion(Sink<Iterable<int>> sink) =>
      _UTF16DecoderSink(this, sink);

  /// Throws:
  /// - [FormatException] if the [encoded] input has an odd length, a
  ///   surrogate that is not part of a pair, or a value outside `0..255`,
  ///   unless [allowMalformed] is true.
  @override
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
  int _byteOrder(List<int> encoded) {
    if (encoded.length < 2) return 0;
    final mask = allowMalformed ? 0xFF : -1;
    final b0 = encoded[0] & mask, b1 = encoded[1] & mask;
    if (b0 == 0xFE && b1 == 0xFF) return 1;
    if (b0 == 0xFF && b1 == 0xFE) return -1;
    return 0;
  }

  // Decodes [encoded] from [start] to [end] with the byte order [le] into
  // code points.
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
  // constant [utf16] branch folded away.
  @pragma('vm:prefer-inline')
  int _decodeInto(
    List<int> encoded,
    int start,
    int end,
    bool le,
    List<int> out,
    bool utf16,
  ) {
    final lenient = allowMalformed;
    int i, p = 0, b0, b1, x, y;
    for (i = start; i + 1 < end; i += 2) {
      b0 = encoded[i];
      b1 = encoded[i + 1];
      if (((b0 | b1) & ~0xFF) != 0) {
        if (!lenient) {
          final at = (b0 & ~0xFF) != 0 ? i : i + 1;
          throw FormatException('Invalid byte ${encoded[at]} at $at');
        }
        b0 &= 0xFF;
        b1 &= 0xFF;
      }
      x = le ? (b1 << 8) | b0 : (b0 << 8) | b1;
      if (x < 0xD800 || x > 0xDFFF) {
        out[p++] = x;
        continue;
      }
      // a high surrogate followed by a low one is one code point
      if (x <= 0xDBFF && i + 3 < end) {
        b0 = encoded[i + 2] & 0xFF;
        b1 = encoded[i + 3] & 0xFF;
        y = le ? (b1 << 8) | b0 : (b0 << 8) | b1;
        if (y >= 0xDC00 && y <= 0xDFFF) {
          if (!lenient && (((encoded[i + 2] | encoded[i + 3]) & ~0xFF) != 0)) {
            final at = (encoded[i + 2] & ~0xFF) != 0 ? i + 2 : i + 3;
            throw FormatException('Invalid byte ${encoded[at]} at $at');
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
            ? 'Unpaired high surrogate $x at $i'
            : 'Unpaired low surrogate $x at $i');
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
    if (_le == null) {
      final decoder = _decoder;
      if (decoder.bom) {
        if (data.length < 2) {
          hold(data, 0);
          return;
        }
        final order = decoder._byteOrder(data);
        if (order != 0) start = 2;
        _le = order == 0 ? decoder.littleEndian : order < 0;
      } else {
        _le = decoder.littleEndian;
      }
    }
    int end = data.length - ((data.length - start) & 1);
    // hold back a high surrogate, which may start a pair
    if (end - start >= 2) {
      final b0 = data[end - 2] & 0xFF, b1 = data[end - 1] & 0xFF;
      final x = _le! ? (b1 << 8) | b0 : (b0 << 8) | b1;
      if (x >= 0xD800 && x <= 0xDBFF) end -= 2;
    }
    if (end > start) {
      emit(_decoder._decode(data, start, end, _le!));
    }
    hold(data, end > start ? end : start);
  }

  @override
  void close() {
    final data = join(const <int>[]);
    if (data.isNotEmpty) {
      emit(_le == null
          ? _decoder.convert(data)
          : _decoder._decode(data, 0, data.length, _le!));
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
