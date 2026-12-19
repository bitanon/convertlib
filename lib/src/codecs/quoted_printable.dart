// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import '../core/byte.dart';
import '../core/chunked.dart';
import '../core/codec.dart';

// ignore: constant_identifier_names
const int __ = -1;

const int _equals = 0x3d; // =
const int _underscore = 0x5f; // _
const int _space = 0x20;
const int _tab = 0x09;
const int _cr = 0x0d;
const int _lf = 0x0a;
const int _dot = 0x2e;

// The longest line, not counting its line break. A line that ends with a
// soft line break has one character less, plus the `=`.
const int _maxLine = 76;

// ========================================================
// Quoted-Printable Alphabets
// ========================================================

const _qpHexEncoding = <int>[
  0x30, 0x31, 0x32, 0x33, 0x34, 0x35, 0x36, 0x37, //
  0x38, 0x39, 0x41, 0x42, 0x43, 0x44, 0x45, 0x46,
];
const _qpHexDecoding = <int>[
  __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, //
  __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __,
  __, __, __, __, __, __, __, __, __, __, 00, 01, 02, 03, 04, 05, 06, 07, 08,
  09, __, __, __, __, __, __, __, 10, 11, 12, 13, 14, 15, __, __, __, __, __,
  __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __,
  __, __, 10, 11, 12, 13, 14, 15, __, __, __, __, __, __, __, __, __, __, __,
];
const _qpHeaderSafe = <int>[
  __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, //
  __, __, __, __, __, __, __, __, __, __, __, __, __, __, 62, __, __, __, __,
  __, __, __, __, 63, 64, __, 65, __, 66, 52, 53, 54, 55, 56, 57, 58, 59, 60,
  61, __, __, __, __, __, __, __, 00, 01, 02, 03, 04, 05, 06, 07, 08, 09, 10,
  11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, __, __, __, __,
  __, __, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 40, 41, 42,
  43, 44, 45, 46, 47, 48, 49, 50, 51, __, __, __, __, __, __, __, __, __, __,
];

@pragma('vm:prefer-inline')
bool _isSpace(int x) => x == _space || x == _tab;

// The value of the hexadecimal digit [x], or -1.
@pragma('vm:prefer-inline')
int _hex(int x) => x >= 0 && x < _qpHexDecoding.length ? _qpHexDecoding[x] : -1;

// ========================================================
// Quoted-Printable Encoder
// ========================================================

/// The state of a quoted-printable conversion, kept between the chunks of a
/// chunked conversion.
class _State {
  /// The number of characters in the current output line, when encoding.
  int column = 0;

  /// The number of input elements the last call converted.
  int consumed = 0;

  /// Whether the last decoding stopped at a run of spaces and tabs, after a
  /// `=` or not, that reaches the end of its input: more spaces and tabs
  /// leave it stopped at the same place.
  bool spaces = false;
}

/// Writes each byte that is a printable ASCII character other than `=` as it
/// is, and every other byte as `=` followed by its two uppercase hexadecimal
/// digits, in lines of at most 76 characters.
///
/// A space or tab is written as it is, unless it ends a line, and so is a
/// `.`, unless it is the whole line. A line that would be longer ends with a
/// soft line break, `=` and CRLF. Unless [binary], each CRLF of the input is
/// a line break of the output.
class _QPEncoder extends ByteEncoder {
  /// Whether CR and LF are always escaped, instead of a CRLF being written as
  /// a line break.
  final bool binary;

  const _QPEncoder(this.binary) : super(bits: 7);

  @override
  Sink<Iterable<int>> startChunkedConversion(Sink<Iterable<int>> sink) =>
      _QPEncoderSink(this, sink);

  // The most characters [n] bytes encode to: 3 per byte, and a soft line
  // break of 3 before at most one byte in 25, as 25 escapes of 3 fill a
  // line. A chunk that starts at the end of a line adds a break before its
  // first byte.
  @pragma('vm:prefer-inline')
  static int _capacity(int n) => 3 * n + 3 * (n ~/ 25 + 1);

  @override
  Uint8List convert(List<int> input) {
    final out = Uint8List(_capacity(input.length));
    final p = _encode(input, true, out, _State());
    return out.sublist(0, p);
  }

  // Whether position [i] of [input] is the end of a line: 1 if it is, 0 if it
  // is not, and -1 if that depends on input that has not come yet.
  // In range: [n] is at most the length of [input].
  @pragma('vm:prefer-inline')
  @pragma('vm:unsafe:no-bounds-checks')
  int _lineEnd(List<int> input, int i, int n, bool last) {
    if (i >= n) return last ? 1 : -1;
    if (binary || input[i] != _cr) return 0;
    if (i + 1 >= n) return last ? 0 : -1;
    return input[i + 1] == _lf ? 1 : 0;
  }

  // Encodes [input] into [out] from the column in [state], and returns the
  // output length. Unless [last], it stops before the first byte whose
  // encoding depends on the bytes after [input], and records in [state] how
  // many it encoded.
  //
  // In range: reads stay below the length, and every caller sizes [out] with
  // [_capacity], the most any bytes can take whatever their values: at most
  // 3 characters a byte, and a soft line break of 3 at most once per 25
  // bytes, as the column must grow past 72 first, and once at the start.
  @pragma('vm:unsafe:no-bounds-checks')
  int _encode(List<int> input, bool last, Uint8List out, _State state) {
    const hex = _qpHexEncoding;
    final int n = input.length;
    int i = 0, p = 0, b, e, t, col = state.column;
    while (i < n) {
      e = _lineEnd(input, i, n, last);
      if (e < 0) break;
      if (e == 1) {
        out[p++] = _cr;
        out[p++] = _lf;
        col = 0;
        i += 2;
        continue;
      }
      e = _lineEnd(input, i + 1, n, last);
      if (e < 0) break;
      b = input[i] & 0xFF;
      if (b == _dot && col == 0 && e == 1) {
        t = 3; // a line of a single `.` ends an SMTP message
      } else if (b > 0x20 && b < 0x7F && b != _equals) {
        t = 1;
      } else if (e == 0 && (b == _space || b == _tab)) {
        t = 1;
      } else {
        t = 3;
      }
      // Only the last part of a line may use the column of the `=`.
      if (col + t >= _maxLine && (e == 0 || col + t > _maxLine)) {
        out[p++] = _equals;
        out[p++] = _cr;
        out[p++] = _lf;
        col = 0;
      }
      if (t == 1) {
        out[p++] = b;
      } else {
        out[p++] = _equals;
        out[p++] = hex[b >>> 4];
        out[p++] = hex[b & 15];
      }
      col += t;
      i++;
    }
    state.column = col;
    state.consumed = i;
    return p;
  }
}

/// The sink of a chunked quoted-printable encoding. It keeps the column
/// between chunks, and holds back the bytes whose encoding depends on the
/// next chunk.
class _QPEncoderSink extends ChunkedSink {
  final _State _state = _State();

  _QPEncoderSink(_QPEncoder super.converter, super.sink);

  @pragma('vm:prefer-inline')
  void _run(List<int> data, bool last) {
    final encoder = converter as _QPEncoder;
    final out = Uint8List(_QPEncoder._capacity(data.length));
    final p = encoder._encode(data, last, out, _state);
    emit(out.sublist(0, p));
  }

  @override
  @pragma('vm:prefer-inline')
  void add(Iterable<int> chunk) {
    final data = join(chunk);
    _run(data, false);
    hold(data, _state.consumed);
  }

  @override
  @pragma('vm:prefer-inline')
  void close() {
    final data = join(const <int>[]);
    release();
    if (data.isNotEmpty) _run(data, true);
    sink.close();
  }
}

/// Writes each byte that is safe in any part of a header (letters, digits,
/// and `!*+-/`) as it is, a space as `_`, and every other byte as `=`
/// followed by its two uppercase hexadecimal digits.
class _QEncoder extends ByteEncoder {
  const _QEncoder() : super(bits: 7);

  @override
  @pragma('vm:prefer-inline')
  Sink<Iterable<int>> startChunkedConversion(Sink<Iterable<int>> sink) =>
      ChunkedSink(this, sink);

  @override
  Uint8List convert(List<int> input) {
    const hex = _qpHexEncoding;
    const table = _qpHeaderSafe;
    final int n = input.length;
    int i, b, p = 0, m = n;
    for (i = 0; i < n; i++) {
      b = input[i] & 0xFF;
      if (b != _space && (b >= table.length || table[b] < 0)) m += 2;
    }
    final out = Uint8List(m);
    for (i = 0; i < n; i++) {
      b = input[i] & 0xFF;
      if (b < table.length && table[b] >= 0) {
        out[p++] = b;
      } else if (b == _space) {
        out[p++] = _underscore;
      } else {
        out[p] = _equals;
        out[p + 1] = hex[b >>> 4];
        out[p + 2] = hex[b & 15];
        p += 3;
      }
    }
    return out;
  }
}

// ========================================================
// Quoted-Printable Decoder
// ========================================================

/// Reads each `=` followed by two hexadecimal digits, in either case, as the
/// byte they encode, and every other character as its code.
///
/// Unless [header], a soft line break (`=`, then any spaces and tabs, then a
/// CRLF, an LF, or the end) is dropped, as are the spaces and tabs that end a
/// line. If [header], an `_` is read as a space.
///
/// A `=` that starts neither is kept as it is, as RFC 2045 suggests.
class _QPDecoder extends ByteDecoder {
  /// Whether this reads the Q encoding of RFC 2047.
  final bool header;

  final int? maxRunLength;

  const _QPDecoder(this.header, [this.maxRunLength]) : super(bits: 7);

  // Count literal spaces and tabs in the encoded body. Check each new
  // chunk before joining or retaining it, including whitespace after '='.
  int checkWhitespace(List<int> input, int run) {
    final limit = maxRunLength;
    if (limit == null) return 0;
    for (int i = 0; i < input.length; i++) {
      if (!_isSpace(input[i])) {
        run = 0;
      } else if (++run > limit) {
        throw FormatException('Whitespace run exceeds $limit characters');
      }
    }
    return run;
  }

  @override
  @pragma('vm:prefer-inline')
  Sink<Iterable<int>> startChunkedConversion(Sink<Iterable<int>> sink) =>
      _QPDecoderSink(this, sink);

  /// Throws:
  /// - [FormatException] if [encoded] has a value outside 0..255 or
  ///   exceeds the configured whitespace limit.
  @override
  @pragma('vm:prefer-inline')
  Uint8List convert(List<int> encoded) {
    checkWhitespace(encoded, 0);
    final out = Uint8List(encoded.length);
    final p = _decode(encoded, true, out, _State());
    return p == out.length ? out : out.sublist(0, p);
  }

  // Decodes [encoded] into [out], and returns the output length. Unless
  // [last], it stops before the first character whose meaning depends on the
  // characters after [encoded], and records in [state] how many it decoded.
  //
  // In range: reads stay below the length, and every caller sizes [out] as
  // [encoded]: each byte written consumes at least one character, so [p]
  // never passes [i].
  @pragma('vm:unsafe:no-bounds-checks')
  int _decode(List<int> encoded, bool last, Uint8List out, _State state) {
    final int n = encoded.length;
    int i = 0, k, p = 0, x, d1, d2;
    bool spaces = false;
    while (i < n) {
      x = encoded[i];
      if (x < 0 || x > 0xFF) {
        throw FormatException('Invalid character at $i');
      }
      if (x == _equals) {
        if (i + 2 >= n && !last) break;
        if (i + 2 < n &&
            (d1 = _hex(encoded[i + 1])) >= 0 &&
            (d2 = _hex(encoded[i + 2])) >= 0) {
          out[p++] = (d1 << 4) | d2;
          i += 3;
          continue;
        }
        if (!header) {
          // a soft line break, with any spaces a transport added
          for (k = i + 1; k < n && _isSpace(encoded[k]); k++) {}
          if (k == n) {
            if (!last) {
              spaces = true;
              break;
            }
            i = n;
            continue;
          }
          if (encoded[k] == _lf) {
            i = k + 1;
            continue;
          }
          if (encoded[k] == _cr) {
            if (k + 1 == n && !last) break;
            if (k + 1 < n && encoded[k + 1] == _lf) {
              i = k + 2;
              continue;
            }
          }
        }
        // RFC 2045, section 6.7, note (2): keep the `=` and the character
        // after it as they are.
        out[p++] = x;
        i++;
        if (i < n) {
          x = encoded[i];
          if (x >= 0 && x <= 0xFF && x != _cr && x != _lf) {
            out[p++] = x;
            i++;
          }
        }
      } else if (header) {
        out[p++] = x == _underscore ? _space : x;
        i++;
      } else if (_isSpace(x)) {
        // spaces that end a line are dropped
        for (k = i + 1; k < n && _isSpace(encoded[k]); k++) {}
        if (k == n && !last) {
          spaces = true;
          break;
        }
        if (k == n || encoded[k] == _cr || encoded[k] == _lf) {
          i = k;
          continue;
        }
        for (; i < k; i++) {
          out[p++] = encoded[i];
        }
      } else {
        out[p++] = x;
        i++;
      }
    }
    state.consumed = i;
    state.spaces = spaces;
    return p;
  }

  /// [convert], reading the code units of the [String] directly.
  @override
  Uint8List decode(String input) {
    if (maxRunLength != null) {
      checkWhitespace(input.codeUnits, 0);
    }
    final out = Uint8List(input.length);
    final p = _decodeUnits(input, out);
    return p == out.length ? out : out.sublist(0, p);
  }

  // [_decode] of all of [encoded], reading its code units directly.
  //
  // In range: as in [_decode]: reads stay below the length, and [out] is
  // as long as [encoded].
  @pragma('vm:unsafe:no-bounds-checks')
  int _decodeUnits(String encoded, Uint8List out) {
    final int n = encoded.length;
    int i = 0, k, p = 0, x, d1, d2;
    while (i < n) {
      x = encoded.codeUnitAt(i);
      if (x > 0xFF) {
        throw FormatException('Invalid character at $i');
      }
      if (x == _equals) {
        if (i + 2 < n &&
            (d1 = _hex(encoded.codeUnitAt(i + 1))) >= 0 &&
            (d2 = _hex(encoded.codeUnitAt(i + 2))) >= 0) {
          out[p++] = (d1 << 4) | d2;
          i += 3;
          continue;
        }
        if (!header) {
          // a soft line break, with any spaces a transport added
          for (k = i + 1; k < n && _isSpace(encoded.codeUnitAt(k)); k++) {}
          if (k == n) {
            i = n;
            continue;
          }
          if (encoded.codeUnitAt(k) == _lf) {
            i = k + 1;
            continue;
          }
          if (encoded.codeUnitAt(k) == _cr &&
              k + 1 < n &&
              encoded.codeUnitAt(k + 1) == _lf) {
            i = k + 2;
            continue;
          }
        }
        // RFC 2045, section 6.7, note (2): keep the `=` and the character
        // after it as they are.
        out[p++] = x;
        i++;
        if (i < n) {
          x = encoded.codeUnitAt(i);
          if (x <= 0xFF && x != _cr && x != _lf) {
            out[p++] = x;
            i++;
          }
        }
      } else if (header) {
        out[p++] = x == _underscore ? _space : x;
        i++;
      } else if (_isSpace(x)) {
        // spaces that end a line are dropped
        for (k = i + 1; k < n && _isSpace(encoded.codeUnitAt(k)); k++) {}
        if (k == n ||
            encoded.codeUnitAt(k) == _cr ||
            encoded.codeUnitAt(k) == _lf) {
          i = k;
          continue;
        }
        for (; i < k; i++) {
          out[p++] = encoded.codeUnitAt(i);
        }
      } else {
        out[p++] = x;
        i++;
      }
    }
    return p;
  }
}

/// The sink of a chunked quoted-printable decoding. It holds back the
/// characters whose meaning depends on the next chunk: an escape or soft line
/// break cut by the end of a chunk, and spaces that may end a line.
class _QPDecoderSink extends ChunkedSink {
  final _State _state = _State();
  int _runLength = 0;

  _QPDecoderSink(_QPDecoder super.converter, super.sink);

  @pragma('vm:prefer-inline')
  void _run(List<int> data, bool last) {
    final decoder = converter as _QPDecoder;
    final out = Uint8List(data.length);
    final p = decoder._decode(data, last, out, _state);
    emit(out.sublist(0, p));
  }

  @override
  void add(Iterable<int> chunk) {
    final List<int> list = chunk is List<int> ? chunk : List<int>.of(chunk);
    _runLength = (converter as _QPDecoder).checkWhitespace(list, _runLength);
    // More of the run of spaces and tabs the input stopped at: hold it too,
    // without copying and decoding the run again.
    if (_state.spaces && _allSpaces(list)) {
      extend(list);
      return;
    }
    final data = join(list);
    _run(data, false);
    hold(data, _state.consumed);
  }

  @override
  void close() {
    final data = join(const <int>[]);
    release();
    if (data.isNotEmpty) _run(data, true);
    sink.close();
  }

  // Whether every element of [list] is a space or a tab.
  @pragma('vm:prefer-inline')
  static bool _allSpaces(List<int> list) {
    for (int i = 0; i < list.length; i++) {
      if (!_isSpace(list[i])) return false;
    }
    return true;
  }
}

// ========================================================
// Quoted-Printable Codec
// ========================================================

/// Encodes an 8-bit integer sequence as quoted-printable text, and decodes it
/// back, as [RFC 2045, section 6.7][rfc2045] describes for MIME bodies, and
/// [RFC 2047, section 4.2][rfc2047] for headers.
///
/// Each byte that is a printable ASCII character is written as it is, and
/// every other byte as `=` followed by its two uppercase hexadecimal digits:
/// the UTF-8 of `café = 1` encodes to `caf=C3=A9 =3D 1`.
///
/// Decoding is lenient, as RFC 2045 suggests: hexadecimal digits may be in
/// either case, and a `=` that starts neither an escape nor a soft line
/// break, like any other character, is kept as it is. Decoding rejects
/// values outside 0..255. Use [QuotedPrintableCodec.withWhitespaceLimit]
/// to also bound the whitespace a body decoder can hold between chunks.
///
/// [rfc2045]: https://datatracker.ietf.org/doc/html/rfc2045#section-6.7
/// [rfc2047]: https://datatracker.ietf.org/doc/html/rfc2047#section-4.2
///
/// {@category Byte encodings}
final class QuotedPrintableCodec extends IterableCodec {
  @override
  final ByteEncoder encoder;

  @override
  final ByteDecoder decoder;

  const QuotedPrintableCodec._({
    required this.encoder,
    required this.decoder,
  });

  /// Like [standard], with a limit on consecutive literal spaces and tabs
  /// in the encoded body. Escapes such as `=20` do not count.
  ///
  /// A streaming decoder holds trailing whitespace until it can tell
  /// whether the line ends. Decoding throws [FormatException] when a run
  /// exceeds [maxRunLength], even across chunks or after a soft break's
  /// `=`. The limit also applies to whole inputs. Encoding is unchanged.
  ///
  /// Throws [ArgumentError] if [maxRunLength] is negative.
  factory QuotedPrintableCodec.withWhitespaceLimit(int maxRunLength) {
    if (maxRunLength < 0) {
      throw ArgumentError.value(
          maxRunLength, 'maxRunLength', 'must be non-negative');
    }
    return QuotedPrintableCodec._(
      encoder: standard.encoder,
      decoder: _QPDecoder(false, maxRunLength),
    );
  }

  /// Codec instance for text, as [RFC 2045, section 6.7][rfc] describes. It
  /// writes as they are the printable ASCII characters other than `=`:
  /// ```
  /// !"#$%&'()*+,-./0123456789:;<>?@ABCDEFGHIJKLMNOPQRSTUVWXYZ[\]^_`abcdefghijklmnopqrstuvwxyz{|}~
  /// ```
  ///
  /// A space or tab is written as it is, unless it ends a line. Each CRLF of
  /// the input is a line break, and a CR or LF on its own is escaped, so any
  /// bytes decode back exactly. Lines have at most 76 characters: a longer
  /// one is split with a soft line break, `=` and CRLF.
  ///
  /// Decoding drops soft line breaks, also those with an LF only or spaces
  /// after the `=`, and the spaces and tabs at the end of a line, which RFC
  /// 2045 says a transport may have added. Line breaks are kept as they are.
  ///
  /// [rfc]: https://datatracker.ietf.org/doc/html/rfc2045#section-6.7
  static const QuotedPrintableCodec standard = QuotedPrintableCodec._(
    encoder: _QPEncoder(false),
    decoder: _QPDecoder(false),
  );

  /// Codec instance like [standard], for binary data: a CRLF of the input is
  /// escaped as `=0D=0A` too, so the output has only soft line breaks.
  static const QuotedPrintableCodec binary = QuotedPrintableCodec._(
    encoder: _QPEncoder(true),
    decoder: _QPDecoder(false),
  );

  /// Codec instance for the "Q" encoding of header words, as
  /// [RFC 2047, section 4.2][rfc] describes. It writes as they are only the
  /// characters that are safe in any part of a header, and a space as `_`:
  /// ```
  /// ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789!*+-/
  /// ```
  ///
  /// Lines are not split. This codec encodes only the encoded text, not the
  /// `=?charset?Q?` and `?=` around it. Decoding reads an `_` as a space.
  ///
  /// [rfc]: https://datatracker.ietf.org/doc/html/rfc2047#section-4.2
  static const QuotedPrintableCodec header = QuotedPrintableCodec._(
    encoder: _QEncoder(),
    decoder: _QPDecoder(true),
  );
}
