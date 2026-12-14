// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:convert' show Codec, Converter;
import 'dart:typed_data';

import 'base64/base64.dart';

const int _amp = 0x26; // &
const int _dash = 0x2d; // -

// Whether [c] is a character of the modified Base-64 alphabet of IMAP:
// `A-Z`, `a-z`, `0-9`, `+` and `,`.
@pragma('vm:prefer-inline')
bool _isBase64(int c) =>
    (c >= 0x41 && c <= 0x5A) ||
    (c >= 0x61 && c <= 0x7A) ||
    (c >= 0x30 && c <= 0x39) ||
    c == 0x2B ||
    c == 0x2C;

// Whether [c] is a printable US-ASCII character, which stands for itself.
@pragma('vm:prefer-inline')
bool _isPrintable(int c) => c >= 0x20 && c <= 0x7E;

// ========================================================
// IMAP UTF-7 Encoder
// ========================================================

class _ImapUtf7Encoder extends Converter<String, String> {
  const _ImapUtf7Encoder();

  /// Throws:
  /// - [FormatException] if the [input] has an unpaired surrogate.
  @override
  @pragma('vm:unsafe:no-bounds-checks')
  String convert(String input) {
    // In range: [out] holds more than any input takes (see below), and each
    // index into the table of 64 is 6 bits: masked, or the fewer than 6
    // [bits] left, shifted into place.
    final table = Base64Codec.imap.encoder.alphabet;
    final int n = input.length;
    // An `&` takes 2 characters, and a run of k code units at most
    // 1 + ceil(16k / 6) + 1 <= 5k.
    final out = Uint8List(5 * n);
    // [acc] holds the [bits] of the run not yet written, fewer than 6.
    int i, c, d, k, p = 0, acc = 0, bits = 0;
    bool open = false;
    for (i = 0; i < n; i++) {
      c = input.codeUnitAt(i);
      if (_isPrintable(c)) {
        if (open) {
          if (bits > 0) out[p++] = table[acc << (6 - bits)];
          out[p++] = _dash;
          open = false;
          acc = bits = 0;
        }
        out[p++] = c;
        if (c == _amp) out[p++] = _dash;
        continue;
      }
      d = -1;
      if (c >= 0xD800 && c <= 0xDFFF) {
        if (c > 0xDBFF ||
            i + 1 >= n ||
            (d = input.codeUnitAt(i + 1)) < 0xDC00 ||
            d > 0xDFFF) {
          throw FormatException('Unpaired surrogate at $i');
        }
        i++;
      }
      if (!open) {
        out[p++] = _amp;
        open = true;
      }
      // the code unit, and the low surrogate after a high one
      for (k = 0; k < 2; k++) {
        acc = (acc << 16) | c;
        bits += 16;
        while (bits >= 6) {
          bits -= 6;
          out[p++] = table[(acc >>> bits) & 63];
        }
        acc &= (1 << bits) - 1;
        if (d < 0) break;
        c = d;
        d = -1;
      }
    }
    if (open) {
      if (bits > 0) out[p++] = table[acc << (6 - bits)];
      out[p++] = _dash;
    }
    return String.fromCharCodes(out, 0, p);
  }
}

// ========================================================
// IMAP UTF-7 Decoder
// ========================================================

class _ImapUtf7Decoder extends Converter<String, String> {
  /// Whether input that an encoder must not write is accepted, if it can be
  /// decoded.
  final bool lenient;

  const _ImapUtf7Decoder(this.lenient);

  /// Throws:
  /// - [FormatException] if the [input] cannot be decoded: an encoded run
  ///   that is not valid modified Base-64, has more characters than its code
  ///   units need, is not whole UTF-16 code units, or has an unpaired
  ///   surrogate. Unless [lenient], also if it is not in the one form an
  ///   encoder writes: an `&` that starts neither `&-` nor an encoded run, a
  ///   run that does not end with `-`, two runs in a row, a run that encodes
  ///   a printable ASCII character, or a character outside printable ASCII.
  @override
  @pragma('vm:unsafe:no-bounds-checks')
  String convert(String input) {
    // In range: [out] holds more than any input decodes to (see below), and
    // only a character that [_isBase64] accepts, below 128, indexes the
    // table of 133.
    final table = Base64Codec.imap.decoder.alphabet;
    final int n = input.length;
    // A run of k characters decodes to fewer than k code units.
    final out = Uint16List(n);
    int i = 0, j, k, c, u, p = 0, acc, bits, high;
    bool afterRun = false, closed;
    while (i < n) {
      c = input.codeUnitAt(i);
      if (c != _amp) {
        if (!lenient && !_isPrintable(c)) {
          throw FormatException('Invalid character at $i');
        }
        out[p++] = c;
        afterRun = false;
        i++;
        continue;
      }
      for (j = i + 1; j < n && _isBase64(input.codeUnitAt(j)); j++) {}
      closed = j < n && input.codeUnitAt(j) == _dash;
      if (j == i + 1) {
        // `&-` is `&`; a lenient decoder keeps an `&` that starts nothing.
        if (!closed && !lenient) {
          throw FormatException('Invalid & at $i');
        }
        out[p++] = _amp;
        afterRun = false;
        i = closed ? j + 1 : i + 1;
        continue;
      }
      if (!lenient) {
        if (afterRun) {
          throw FormatException('Encoded run right after another at $i');
        }
        if (!closed) {
          throw FormatException('Encoded run without its - at $i');
        }
      }
      // [acc] holds the [bits] not yet decoded, fewer than 16, and [high] a
      // high surrogate waiting for its low one, or -1.
      acc = bits = 0;
      high = -1;
      for (k = i + 1; k < j; k++) {
        acc = (acc << 6) | table[input.codeUnitAt(k)];
        bits += 6;
        if (bits < 16) continue;
        bits -= 16;
        u = acc >>> bits;
        acc &= (1 << bits) - 1;
        if (high >= 0) {
          if (u < 0xDC00 || u > 0xDFFF) {
            throw FormatException('Unpaired surrogate in the run at $i');
          }
          out[p++] = high;
          out[p++] = u;
          high = -1;
        } else if (u >= 0xD800 && u <= 0xDBFF) {
          high = u;
        } else if (u >= 0xDC00 && u <= 0xDFFF) {
          throw FormatException('Unpaired surrogate in the run at $i');
        } else if (!lenient && _isPrintable(u)) {
          throw FormatException('Printable ASCII encoded at $i');
        } else {
          out[p++] = u;
        }
      }
      if (high >= 0) {
        throw FormatException('Unpaired surrogate in the run at $i');
      }
      // 6 or more leftover bits are a partial character, even if zero, as in
      // the UTF-7 of RFC 2152; with 8 or more, also a partial code unit.
      if (bits >= 6) {
        throw FormatException('Encoded run with extra characters at $i');
      }
      if (acc != 0) {
        throw FormatException('Encoded run with non-zero leftover bits at $i');
      }
      afterRun = closed;
      i = closed ? j + 1 : j;
    }
    return String.fromCharCodes(out, 0, p);
  }
}

// ========================================================
// IMAP UTF-7 Codec
// ========================================================

/// Encodes a mailbox name as the modified UTF-7 of IMAP, and decodes it back,
/// as [RFC 3501, section 5.1.3][rfc3501] describes.
///
/// Each printable US-ASCII character (U+0020 to U+007E) stands for itself,
/// except `&`, which is written as `&-`. Each run of other characters is
/// written as `&`, the modified Base-64 of its UTF-16 code units in
/// big-endian order ([Base64Codec.imap]), and `-`:
/// `~peter/mail/台北/日本語` encodes to `~peter/mail/&U,BTFw-/&ZeVnLIqe-`.
///
/// The instances differ only in decoding: [standard] accepts only the one
/// form an encoder writes, and [lenient] any input it can decode.
///
/// [rfc3501]: https://datatracker.ietf.org/doc/html/rfc3501#section-5.1.3
///
/// {@category Text encodings}
final class ImapUtf7Codec extends Codec<String, String> {
  @override
  final Converter<String, String> encoder;

  @override
  final Converter<String, String> decoder;

  const ImapUtf7Codec._({
    required this.encoder,
    required this.decoder,
  });

  /// Codec instance for IMAP mailbox names, as [RFC 3501][rfc3501] writes
  /// them. The modified Base-64 alphabet is:
  /// ```
  /// ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+,
  /// ```
  ///
  /// Decoding accepts only the form an encoder must write, and throws a
  /// [FormatException] on any other: printable ASCII encoded in Base-64, a
  /// run without its closing `-`, two runs in a row, an `&` that starts
  /// neither `&-` nor a run, or a character outside printable ASCII.
  ///
  /// [rfc3501]: https://datatracker.ietf.org/doc/html/rfc3501#section-5.1.3
  static const ImapUtf7Codec standard = ImapUtf7Codec._(
    encoder: _ImapUtf7Encoder(),
    decoder: _ImapUtf7Decoder(false),
  );

  /// Codec instance like [standard], whose decoder accepts any input it can
  /// decode: printable ASCII encoded in Base-64, two runs in a row, a run
  /// without its closing `-` (it ends at the first character outside the
  /// alphabet), an `&` that starts nothing (it is kept), and characters
  /// outside printable ASCII (kept as they are).
  ///
  /// It still throws a [FormatException] on a run that is not valid
  /// Base-64, has more characters than its code units need, is not whole
  /// UTF-16 code units, or has an unpaired surrogate.
  static const ImapUtf7Codec lenient = ImapUtf7Codec._(
    encoder: _ImapUtf7Encoder(),
    decoder: _ImapUtf7Decoder(true),
  );
}
