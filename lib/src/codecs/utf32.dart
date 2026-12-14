// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import '../core/bit.dart';
import '../core/chunked.dart';
import '../core/codec.dart';

// ========================================================
// UTF-32 Encoder
// ========================================================

/// Encodes a sequence of Unicode code points into UTF-32 octets.
///
/// Each code point in `U+0000..U+10FFFF` is written as one 32-bit code unit,
/// in [littleEndian] or big-endian byte order. A UTF-16 surrogate pair in the
/// input is combined into the one code point it encodes. Based on the
/// [Unicode Standard, section 3.9][u39].
///
/// [u39]: https://www.unicode.org/versions/Unicode15.0.0/ch03.pdf
///
/// {@category Text encodings}
final class UTF32Encoder extends BitEncoder {
  /// Whether each code unit is written with its low byte first.
  final bool littleEndian;

  /// Whether the output starts with a byte order mark (U+FEFF).
  final bool bom;

  /// Creates a new [UTF32Encoder] instance.
  ///
  /// Parameters:
  /// - If [littleEndian] is true, each code unit is written with its low
  ///   byte first. Otherwise, its high byte is first.
  /// - If [bom] is true, the output starts with a byte order mark.
  const UTF32Encoder({this.littleEndian = false, this.bom = false});

  @override
  int get source => 32;

  @override
  int get target => 8;

  /// Starts a chunked conversion that writes the UTF-32 octets of each chunk
  /// of code points to [sink].
  ///
  /// A high surrogate at the end of a chunk is held back until the next
  /// chunk, so a surrogate pair may be split between two chunks, and the byte
  /// order mark, if any, is written once. The output is the same as
  /// [convert] of the whole input.
  @override
  @pragma('vm:prefer-inline')
  Sink<Iterable<int>> startChunkedConversion(Sink<Iterable<int>> sink) =>
      _UTF32EncoderSink(this, sink);

  /// Throws:
  /// - [FormatException] if the [input] has a value outside
  ///   `U+0000..U+10FFFF`, or a surrogate that is not part of a pair.
  @override
  @pragma('vm:prefer-inline')
  Uint8List convert(List<int> input) => _encode(input, bom);

  /// Encodes the UTF-16 code units of [input] into UTF-32 octets.
  ///
  /// This is the same as [convert] of `input.codeUnits`.
  ///
  /// Throws:
  /// - [FormatException] if the [input] has a surrogate that is not part of
  ///   a pair.
  @pragma('vm:prefer-inline')
  Uint8List encode(String input) => _encode(input.codeUnits, bom);

  // Encodes [input], after a byte order mark if [mark] is true.
  //
  // In range: [out] holds 4 octets per element and 4 for the mark, and no
  // element writes more: a code point 4, a surrogate pair 4 for its two
  // units, the second read only below [len].
  @pragma('vm:unsafe:no-bounds-checks')
  Uint8List _encode(List<int> input, bool mark) {
    final int len = input.length;
    final le = littleEndian;
    int i, p = 0, x, y;
    final out = Uint8List(4 * len + 4);
    if (mark) {
      // FF FE 00 00 or 00 00 FE FF
      out[le ? 0 : 3] = 0xFF;
      out[le ? 1 : 2] = 0xFE;
      p = 4;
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
        y = input[++i];
        if (y < 0xDC00 || y > 0xDFFF) {
          throw FormatException('Invalid surrogate pair at $i');
        }
        x = 0x10000 + (((x - 0xD800) << 10) | (y - 0xDC00));
      }
      // the top octet is always 0, as in the new buffer
      if (le) {
        out[p] = x;
        out[p + 1] = x >>> 8;
        out[p + 2] = x >>> 16;
      } else {
        out[p + 1] = x >>> 16;
        out[p + 2] = x >>> 8;
        out[p + 3] = x;
      }
      p += 4;
    }
    return p == out.length ? out : out.sublist(0, p);
  }
}

/// The sink of a chunked UTF-32 encoding. It holds back a high surrogate at
/// the end of a chunk, and writes the byte order mark once.
class _UTF32EncoderSink extends ChunkedSink {
  // Whether the byte order mark is still to be written.
  bool _mark;

  _UTF32EncoderSink(UTF32Encoder super.converter, super.sink)
      : _mark = converter.bom;

  UTF32Encoder get _encoder => converter as UTF32Encoder;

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
    return _encoder._encode(data.sublist(start, end), mark);
  }

  @override
  void close() {
    if (_mark) {
      // Nothing was written yet: the byte order mark comes before the
      // held-back input, or alone, as for an empty input.
      _mark = false;
      emit(_encoder._encode(const <int>[], true));
    }
    super.close();
  }
}

// ========================================================
// UTF-32 Decoder
// ========================================================

// True only where integers are doubles: dart2js.
const bool _web = identical(0, 0.0);

// Whether [a] or [b] is outside `0..255`. On the web, `|` and `&` keep only
// the low 32 bits, so 0x100000041 would pass as 0x41: compare instead.
@pragma('vm:prefer-inline')
bool _notBytes(int a, int b) =>
    _web ? a < 0 || a > 0xFF || b < 0 || b > 0xFF : ((a | b) & ~0xFF) != 0;

// Whether any of [a], [b], [c] and [d] is outside `0..255`, as [_notBytes].
@pragma('vm:prefer-inline')
bool _notBytes4(int a, int b, int c, int d) =>
    _web ? _notBytes(a, b) || _notBytes(c, d) : ((a | b | c | d) & ~0xFF) != 0;

/// Decodes UTF-32 octets back into a sequence of Unicode code points.
///
/// Each 32-bit code unit, in [littleEndian] or big-endian byte order, is a
/// code point. Based on the [Unicode Standard, section 3.9][u39].
///
/// If [bom] is true, a byte order mark at the start chooses the byte order
/// (`00 00 FE FF` big-endian, `FF FE 00 00` little-endian) and is removed;
/// without one, [littleEndian] chooses it. If [bom] is false, a leading
/// U+FEFF is decoded like any other code point.
///
/// By default, malformed input throws a [FormatException]. With
/// [allowMalformed], an input element outside `0..255` is clipped to its low
/// 8 bits, and each code unit that is a surrogate or above U+10FFFF, and 1
/// to 3 bytes left at the end, decode to `U+FFFD`.
///
/// [u39]: https://www.unicode.org/versions/Unicode15.0.0/ch03.pdf
///
/// {@category Text encodings}
final class UTF32Decoder extends BitDecoder {
  /// Whether each code unit has its low byte first, unless a byte order mark
  /// says otherwise.
  final bool littleEndian;

  /// Whether a byte order mark at the start chooses the byte order, and is
  /// removed.
  final bool bom;

  /// Whether malformed input is tolerated instead of rejected.
  ///
  /// If true, an input element outside `0..255` is clipped to its low 8
  /// bits, and each code unit that is a surrogate or above U+10FFFF, and 1 to
  /// 3 bytes left at the end, decode to `U+FFFD`. If false, these throw a
  /// [FormatException].
  final bool allowMalformed;

  /// Creates a new [UTF32Decoder] instance.
  ///
  /// Parameters:
  /// - If [littleEndian] is true, each code unit has its low byte first,
  ///   unless a byte order mark says otherwise.
  /// - If [bom] is true, a byte order mark at the start chooses the byte
  ///   order, and is removed.
  /// - [allowMalformed] tolerates malformed input instead of throwing.
  const UTF32Decoder({
    this.littleEndian = false,
    this.bom = false,
    this.allowMalformed = false,
  });

  @override
  int get source => 8;

  @override
  int get target => 32;

  /// Starts a chunked conversion that writes the code points of each chunk of
  /// UTF-32 octets to [sink].
  ///
  /// A code unit cut by the end of a chunk is held back until the next chunk.
  /// The output is the same as [convert] of the whole input, and so are the
  /// inputs that throw a [FormatException], though the position in the
  /// message counts from the start of a chunk instead of the input.
  @override
  @pragma('vm:prefer-inline')
  Sink<Iterable<int>> startChunkedConversion(Sink<Iterable<int>> sink) =>
      _UTF32DecoderSink(this, sink);

  /// Throws:
  /// - [FormatException] if the [encoded] input has a length that is not a
  ///   multiple of 4, a code unit that is a surrogate or above U+10FFFF, or
  ///   a value outside `0..255`, unless [allowMalformed] is true.
  @override
  @pragma('vm:prefer-inline')
  List<int> convert(List<int> encoded) {
    final order = bom ? _byteOrder(encoded) : 0;
    final le = order == 0 ? littleEndian : order < 0;
    return _decode(encoded, order == 0 ? 0 : 4, encoded.length, le);
  }

  /// Decodes UTF-32 octets in [encoded] directly to a [String].
  ///
  /// This is a faster equivalent of `String.fromCharCodes(convert(encoded))`
  /// that writes the UTF-16 code units of the string, a surrogate pair for a
  /// code point above U+FFFF.
  ///
  /// Throws:
  /// - [FormatException] as [convert] does.
  String decode(List<int> encoded) {
    final order = bom ? _byteOrder(encoded) : 0;
    final le = order == 0 ? littleEndian : order < 0;
    final start = order == 0 ? 0 : 4, end = encoded.length;
    final out = Uint16List((((end - start) >>> 2) << 1) + 1);
    final n = _decodeInto(encoded, start, end, le, out, true);
    return String.fromCharCodes(out, 0, n);
  }

  // Returns 1 if [encoded] starts with a big-endian byte order mark, -1 if
  // with a little-endian one, and 0 if with neither.
  int _byteOrder(List<int> encoded) {
    if (encoded.length < 4) return 0;
    // Strict, the elements are compared whole: on the web, `& -1` would keep
    // only their low 32 bits.
    int b0 = encoded[0], b1 = encoded[1], b2 = encoded[2], b3 = encoded[3];
    if (allowMalformed) {
      b0 &= 0xFF;
      b1 &= 0xFF;
      b2 &= 0xFF;
      b3 &= 0xFF;
    }
    if (b0 == 0 && b1 == 0 && b2 == 0xFE && b3 == 0xFF) return 1;
    if (b0 == 0xFF && b1 == 0xFE && b2 == 0 && b3 == 0) return -1;
    return 0;
  }

  // Decodes [encoded] from [start] to [end] with the byte order [le] into
  // code points.
  @pragma('vm:prefer-inline')
  List<int> _decode(List<int> encoded, int start, int end, bool le) {
    final out = Uint32List(((end - start) >>> 2) + 1);
    final n = _decodeInto(encoded, start, end, le, out, false);
    return n == out.length ? out : out.sublist(0, n);
  }

  // Decodes [encoded] from [start] to [end] with the byte order [le] into
  // [out], and returns the output length. A code point above U+FFFF is
  // written as one value, or as a UTF-16 surrogate pair if [utf16] is true.
  //
  // Inlined so each caller gets a copy for its own typed [out] list, with the
  // constant [utf16] branch folded away. A byte list gets a copy per byte
  // order, from the call to itself with [bytes] true, which says that every
  // element is in `0..255`: it skips the range check, and reads the list
  // without interface calls (1.9-2.3x faster on the VM).
  //
  // In range: reads stay below [end], at most the length of [encoded], and
  // the search for an invalid octet stops within its group of 4. Every
  // caller sizes [out] for one value per 4 octets, or two if [utf16], and
  // one more for a partial last group: no group writes more.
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
    int i, k, p = 0, b0, b1, b2, b3, x;
    for (i = start; i + 3 < end; i += 4) {
      b0 = encoded[i];
      b1 = encoded[i + 1];
      b2 = encoded[i + 2];
      b3 = encoded[i + 3];
      if (!bytes && _notBytes4(b0, b1, b2, b3)) {
        if (!lenient) {
          for (k = i; !_notBytes(encoded[k], 0); k++) {}
          throw FormatException('Invalid byte at $k');
        }
        b0 &= 0xFF;
        b1 &= 0xFF;
        b2 &= 0xFF;
        b3 &= 0xFF;
      }
      // Each byte is shifted into place without reaching bit 31, so this is
      // exact on the web too.
      x = le
          ? (b3 * 0x1000000) + ((b2 << 16) | (b1 << 8) | b0)
          : (b0 * 0x1000000) + ((b1 << 16) | (b2 << 8) | b3);
      if (x <= 0xFFFF) {
        if ((x & 0xF800) == 0xD800) {
          if (!lenient) {
            throw FormatException('Invalid surrogate at $i');
          }
          x = 0xFFFD;
        }
        out[p++] = x;
      } else if (x <= 0x10FFFF) {
        if (utf16) {
          x -= 0x10000;
          out[p++] = 0xD800 | (x >>> 10);
          out[p++] = 0xDC00 | (x & 0x3FF);
        } else {
          out[p++] = x;
        }
      } else {
        if (!lenient) {
          throw FormatException('Above U+10FFFF at $i');
        }
        out[p++] = 0xFFFD;
      }
    }
    if (i < end) {
      if (!lenient) {
        throw FormatException('Invalid length: not a multiple of 4');
      }
      out[p++] = 0xFFFD;
    }
    return p;
  }
}

/// The sink of a chunked UTF-32 decoding. It reads the byte order mark at the
/// start, and holds back a code unit cut by the end of a chunk.
class _UTF32DecoderSink extends ChunkedSink {
  // The byte order once known: true for little-endian.
  bool? _le;

  _UTF32DecoderSink(UTF32Decoder super.converter, super.sink);

  UTF32Decoder get _decoder => converter as UTF32Decoder;

  @override
  void add(Iterable<int> chunk) {
    final data = join(chunk);
    int start = 0;
    bool? le = _le;
    if (le == null) {
      final decoder = _decoder;
      if (decoder.bom && data.length < 4) {
        // wait for the whole byte order mark
        hold(data, 0);
        return;
      }
      final order = decoder.bom ? decoder._byteOrder(data) : 0;
      if (order != 0) start = 4;
      le = order == 0 ? decoder.littleEndian : order < 0;
      _le = le;
    }
    final end = data.length - ((data.length - start) & 3);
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
// UTF-32 Codec
// ========================================================

/// Encodes Unicode code points into UTF-32 octets and decodes them back.
///
/// Based on the [Unicode Standard, section 3.9][u39]. See [bigEndian],
/// [littleEndian] and [standard] for the codec instances, or create one for
/// any other combination of byte order, byte order mark and malformed input
/// handling.
///
/// [u39]: https://www.unicode.org/versions/Unicode15.0.0/ch03.pdf
///
/// {@category Text encodings}
final class UTF32Codec extends IterableCodec {
  // The options as bits: 4 little-endian, 2 byte order mark, 1 lenient. It
  // is the index of the decoder, and without bit 1, of the encoder.
  final int _flags;

  /// Creates a UTF-32 codec.
  ///
  /// Parameters:
  /// - If [littleEndian] is true, each code unit is written with its low byte
  ///   first, and read so unless a byte order mark says otherwise.
  /// - If [bom] is true, the encoder writes a byte order mark first, and the
  ///   decoder reads the byte order from one at the start and removes it.
  /// - If [allowMalformed] is true, the decoder writes `U+FFFD` for malformed
  ///   input instead of throwing. See [UTF32Decoder.allowMalformed].
  const UTF32Codec({
    bool littleEndian = false,
    bool bom = false,
    bool allowMalformed = false,
  }) : _flags =
            (littleEndian ? 4 : 0) | (bom ? 2 : 0) | (allowMalformed ? 1 : 0);

  static const _encoders = [
    UTF32Encoder(),
    UTF32Encoder(bom: true),
    UTF32Encoder(littleEndian: true),
    UTF32Encoder(littleEndian: true, bom: true),
  ];

  static const _decoders = [
    UTF32Decoder(),
    UTF32Decoder(allowMalformed: true),
    UTF32Decoder(bom: true),
    UTF32Decoder(bom: true, allowMalformed: true),
    UTF32Decoder(littleEndian: true),
    UTF32Decoder(littleEndian: true, allowMalformed: true),
    UTF32Decoder(littleEndian: true, bom: true),
    UTF32Decoder(littleEndian: true, bom: true, allowMalformed: true),
  ];

  @override
  UTF32Encoder get encoder => _encoders[_flags >>> 1];

  @override
  UTF32Decoder get decoder => _decoders[_flags];

  /// Codec instance for UTF-32BE: each code unit with its high byte first,
  /// and no byte order mark. A leading U+FEFF is decoded as it is.
  static const UTF32Codec bigEndian = UTF32Codec();

  /// Codec instance for UTF-32LE: each code unit with its low byte first,
  /// and no byte order mark. A leading U+FEFF is decoded as it is.
  static const UTF32Codec littleEndian = UTF32Codec(littleEndian: true);

  /// Codec instance for UTF-32 with a byte order mark: the encoder writes the
  /// mark `00 00 FE FF`, then each code unit with its high byte first. The
  /// decoder reads the byte order from a mark at the start (`00 00 FE FF` or
  /// `FF FE 00 00`) and removes it, and reads big-endian without one, as the
  /// [Unicode Standard, section 3.10][u310] says.
  ///
  /// [u310]: https://www.unicode.org/versions/Unicode15.0.0/ch03.pdf
  static const UTF32Codec standard = UTF32Codec(bom: true);
}
