// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:convert' show Codec, Converter;
import 'dart:typed_data';

import '../core/wipe.dart';
import 'base64/base64.dart';

const int _dash = 0x2d;
const int _lf = 0x0a;

// ignore: constant_identifier_names
const int __ = -1;

/// The values of the table below for white space, `=` and `-`.
const int _space = 64;
const int _equals = 65;
const int _hyphen = 66;

const _pemDecoding = <int>[
  __, __, __, __, __, __, __, __, __, 64, 64, 64, 64, 64, __, __, __, __, __, //
  __, __, __, __, __, __, __, __, __, __, __, __, __, 64, __, __, __, __, __,
  __, __, __, __, __, 62, __, 66, __, 63, 52, 53, 54, 55, 56, 57, 58, 59, 60,
  61, __, __, __, 65, __, __, __, 00, 01, 02, 03, 04, 05, 06, 07, 08, 09, 10,
  11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, __, __, __, __,
  __, __, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 40, 41, 42,
  43, 44, 45, 46, 47, 48, 49, 50, 51, __, __, __, __, __,
];

const String _dashes = '-----';
const String _begin = '-----BEGIN ';
const String _end = '-----END ';

/// One block of PEM text: the [label] of its `BEGIN` and `END` lines, and
/// the [bytes] its Base-64 lines hold, as [RFC-7468][rfc] describes.
///
/// A key, a certificate or a signing request is stored this way: the label
/// names what the bytes are, such as `PUBLIC KEY` or `CERTIFICATE`, and
/// the bytes are that structure in DER, which this library does not read.
///
/// [rfc]: https://datatracker.ietf.org/doc/html/rfc7468
///
/// {@category Byte encodings}
final class PemData {
  /// The label, such as `PUBLIC KEY`. It may be empty.
  final String label;

  /// The bytes of the block. They are not copied.
  final Uint8List bytes;

  /// Creates a block of [bytes] under [label].
  ///
  /// Parameters:
  /// - [label] names the content. It is a sequence of printable ASCII
  ///   characters other than `-`, where one space or one `-` may stand
  ///   between two of them: `RSA PRIVATE KEY`, `X509 CRL`.
  /// - [bytes] is the content. The list is kept, not copied: the one
  ///   [PemDecoder] returns belongs to the caller, who can zero it.
  const PemData(this.label, this.bytes);

  /// Checks the [label]. Throws an [ArgumentError] that names the position
  /// of the first character it may not have.
  void validate() {
    final at = _labelError(label);
    if (at >= 0) {
      throw ArgumentError('Invalid character at $at', 'label');
    }
  }
}

/// Returns the position of the first character that [label] may not have,
/// or -1: a character outside `!` to `~`, or a space or `-` that is not
/// between two other characters.
int _labelError(String label) {
  final int n = label.length;
  bool open = true;
  for (int i = 0; i < n; i++) {
    final c = label.codeUnitAt(i);
    if (c == 0x20 || c == _dash) {
      if (open) return i;
      open = true;
    } else if (c < 0x21 || c > 0x7e) {
      return i;
    } else {
      open = false;
    }
  }
  return open && n > 0 ? n - 1 : -1;
}

/// Whether [c] is white space between the parts of a block: a space, a tab,
/// or a line, vertical tab or form feed character.
@pragma('vm:prefer-inline')
bool _isSpace(int c) => c == 0x20 || (c >= 0x09 && c <= 0x0d);

/// Encodes and decodes one block of PEM text, the textual encoding of
/// [RFC-7468][rfc]:
/// ```
/// -----BEGIN PUBLIC KEY-----
/// MCowBQYDK2VwAyEAGb9ECWmEzf6FQbrBZ9w7lshQhqowtrbLDFw4rXAxZuE=
/// -----END PUBLIC KEY-----
/// ```
///
/// Encoding writes the strict form of the RFC: the Base-64 of
/// [Base64Codec.pem], in lines of 64 characters, with a line feed after
/// every line of the block.
///
/// Decoding takes exactly one block. White space may come before the block,
/// after it, and anywhere in its Base-64; nothing else may. It rejects text
/// around the block, a second block, an `END` line whose label differs, the
/// header lines of the older encrypted form, a character outside the
/// alphabet, and Base-64 that is not padded to a multiple of four
/// characters or has bits left over. [Base64Codec.pem] decodes the body
/// alone and ignores what it does not know.
///
/// Text cannot be zeroed. For a private key, zero the bytes when done, and
/// keep the text no longer than needed.
///
/// [rfc]: https://datatracker.ietf.org/doc/html/rfc7468
///
/// {@category Byte encodings}
final class PemCodec extends Codec<PemData, String> {
  /// Creates a new [PemCodec] instance.
  const PemCodec();

  @override
  final encoder = const PemEncoder();

  @override
  final decoder = const PemDecoder();
}

/// The encoder used by the [PemCodec] codec
///
/// {@category Byte encodings}
final class PemEncoder extends Converter<PemData, String> {
  /// Creates a new [PemEncoder] instance.
  const PemEncoder();

  /// Encodes [input] as one block of PEM text that ends with a line feed.
  ///
  /// Throws an [ArgumentError] if the label has a character it may not
  /// have.
  @override
  String convert(PemData input) {
    input.validate();
    final label = input.label;
    final int n = label.length;
    final body = Base64Codec.pem.encoder.convert(input.bytes);
    final int m = body.length;
    final out = Uint8List(
        _begin.length + _end.length + 2 * (n + 6) + m + (m > 0 ? 1 : 0));
    int p = 0;
    try {
      p = _line(out, p, _begin, label);
      for (int i = 0; i < m; i++) {
        out[p++] = body[i];
      }
      if (m > 0) {
        out[p++] = _lf;
      }
      _line(out, p, _end, label);
      return String.fromCharCodes(out);
    } finally {
      wipe(body);
      wipe(out);
    }
  }

  /// Writes [start], the [label], five dashes and a line feed to [out] at
  /// [p], and returns the position after them.
  static int _line(Uint8List out, int p, String start, String label) {
    for (int i = 0; i < start.length; i++) {
      out[p++] = start.codeUnitAt(i);
    }
    for (int i = 0; i < label.length; i++) {
      out[p++] = label.codeUnitAt(i);
    }
    for (int i = 0; i < 5; i++) {
      out[p++] = _dash;
    }
    out[p++] = _lf;
    return p;
  }
}

/// The decoder used by the [PemCodec] codec
///
/// {@category Byte encodings}
final class PemDecoder extends Converter<String, PemData> {
  /// Creates a new [PemDecoder] instance.
  const PemDecoder();

  /// Decodes [input], which is one block of PEM text, into its label and a
  /// new list of its bytes.
  ///
  /// Throws a [FormatException] if [input] is not exactly one well-formed
  /// block. The message names a position, never the text.
  @override
  PemData convert(String input) {
    final int n = input.length;
    int i = 0;
    while (i < n && _isSpace(input.codeUnitAt(i))) {
      i++;
    }
    if (!input.startsWith(_begin, i)) {
      throw FormatException('No BEGIN line at $i');
    }
    final int from = i + _begin.length;
    final int to = input.indexOf(_dashes, from);
    if (to < 0) {
      throw FormatException('Unfinished BEGIN line at $i');
    }
    final label = input.substring(from, to);
    final int bad = _labelError(label);
    if (bad >= 0) {
      throw FormatException('Invalid label character at ${from + bad}');
    }
    // Three bytes for every four characters, and the bits of a last group.
    final out = Uint8List(((n - to) >> 2) * 3 + 3);
    try {
      const t = _pemDecoding;
      int p = 0, k = 0, acc = 0, pad = 0;
      i = to + _dashes.length;
      while (i < n) {
        // four characters of the alphabet at once, at the start of a group
        if ((k | pad) == 0 && i + 4 <= n) {
          final int a = input.codeUnitAt(i);
          final int b = input.codeUnitAt(i + 1);
          final int c = input.codeUnitAt(i + 2);
          final int d = input.codeUnitAt(i + 3);
          if ((a | b | c | d) < 0x80) {
            final int x = t[a], y = t[b], z = t[c], w = t[d];
            if (((x | y | z | w) & ~63) == 0) {
              out[p] = (x << 2) | (y >> 4);
              out[p + 1] = (y << 4) | (z >> 2);
              out[p + 2] = (z << 6) | w;
              p += 3;
              i += 4;
              continue;
            }
          }
        }
        // one character
        final int c = input.codeUnitAt(i);
        final int v = c < 0x80 ? t[c] : __;
        if (v == _hyphen) break;
        if (v == _space) {
          i++;
          continue;
        }
        if (v == _equals) {
          if (++pad > 2) {
            throw FormatException('Invalid padding at $i');
          }
        } else if (v < 0 || pad > 0) {
          throw FormatException('Invalid character at $i');
        } else {
          acc = (acc << 6) | v;
          if (++k == 4) {
            out[p] = acc >> 16;
            out[p + 1] = acc >> 8;
            out[p + 2] = acc;
            p += 3;
            k = 0;
            acc = 0;
          }
        }
        i++;
      }
      if (i == n) {
        throw FormatException('No END line');
      }
      if (!input.startsWith(_end, i)) {
        throw FormatException('Invalid character at $i');
      }
      if (!input.startsWith(label, i + _end.length) ||
          !input.startsWith(_dashes, i + _end.length + label.length)) {
        throw FormatException('Another label in the END line at $i');
      }
      // A last group of 2 characters and `==` holds a byte and 4 unused
      // bits; one of 3 and `=` holds two bytes and 2 unused bits.
      if (k == 0
          ? pad != 0
          : k + pad != 4 || acc & ((1 << (2 * pad)) - 1) != 0) {
        throw FormatException('Invalid Base-64 before $i');
      }
      if (k == 2) {
        out[p++] = acc >> 4;
      } else if (k == 3) {
        out[p++] = acc >> 10;
        out[p++] = acc >> 2;
      }
      i += _end.length + label.length + _dashes.length;
      for (; i < n; i++) {
        if (!_isSpace(input.codeUnitAt(i))) {
          throw FormatException('Extra character at $i');
        }
      }
      return PemData(label, out.sublist(0, p));
    } finally {
      wipe(out);
    }
  }
}
