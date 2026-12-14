// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:convert' show Codec, Converter;
import 'dart:typed_data';

// ignore: constant_identifier_names
const int __ = -1;

// ========================================================
// Bech32 Alphabets
// ========================================================

const _bech32Encoding = <int>[
  0x71, 0x70, 0x7a, 0x72, 0x79, 0x39, 0x78, 0x38, //
  0x67, 0x66, 0x32, 0x74, 0x76, 0x64, 0x77, 0x30,
  0x73, 0x33, 0x6a, 0x6e, 0x35, 0x34, 0x6b, 0x68,
  0x63, 0x65, 0x36, 0x6d, 0x75, 0x61, 0x37, 0x6c,
];
const _bech32Decoding = <int>[
  __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, //
  __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __, __,
  __, __, __, __, __, __, __, __, __, __, 15, __, 10, 17, 21, 20, 26, 30, 07,
  05, __, __, __, __, __, __, __, 29, __, 24, 13, 25, 09, 08, 23, __, 18, 22,
  31, 27, 19, __, 01, 00, 03, 16, 11, 28, 12, 14, 06, 04, 02, __, __, __, __,
  __, __, 29, __, 24, 13, 25, 09, 08, 23, __, 18, 22, 31, 27, 19, __, 01, 00,
  03, 16, 11, 28, 12, 14, 06, 04, 02, __, __, __, __, __, __, __, __, __, __,
];

// ========================================================
// Checksum
// ========================================================

/// The checksum constant of Bech32 (BIP-173).
const int _bech32Constant = 1;

/// The checksum constant of Bech32m (BIP-350).
const int _bech32mConstant = 0x2bc830a3;

/// The maximum length of a Bech32 string, BIP-173.
const int _maxLength = 90;

/// The XOR of the BCH generators `0x3b6a57b2`, `0x26508e6d`, `0x1ea119fa`,
/// `0x3d4233dd` and `0x2a1462b3` (BIP-173) selected by each bit of the index,
/// so one lookup replaces five conditional XORs per character. The tests
/// compare its checksums with the BIP-173 reference, which uses the
/// generators.
const _polymodStep = <int>[
  0x00000000, 0x3b6a57b2, 0x26508e6d, 0x1d3ad9df, //
  0x1ea119fa, 0x25cb4e48, 0x38f19797, 0x039bc025,
  0x3d4233dd, 0x0628646f, 0x1b12bdb0, 0x2078ea02,
  0x23e32a27, 0x18897d95, 0x05b3a44a, 0x3ed9f3f8,
  0x2a1462b3, 0x117e3501, 0x0c44ecde, 0x372ebb6c,
  0x34b57b49, 0x0fdf2cfb, 0x12e5f524, 0x298fa296,
  0x1756516e, 0x2c3c06dc, 0x3106df03, 0x0a6c88b1,
  0x09f74894, 0x329d1f26, 0x2fa7c6f9, 0x14cd914b,
];

// The checksum state stays below 2^30, so every shift and XOR below is exact
// on the web too, where bitwise operators work on 32 bits.

/// Feeds the 5-bit value [v] into the checksum state [chk].
// In range: [chk] is below 2^30, so `chk >>> 25` is below 32, the length of
// the table.
@pragma('vm:prefer-inline')
@pragma('vm:unsafe:no-bounds-checks')
int _polymod(int chk, int v) =>
    ((chk & 0x1ffffff) << 5) ^ v ^ _polymodStep[chk >>> 25];

/// The checksum state after the expanded human-readable part [hrp]: the high
/// 3 bits of each character, a zero, then the low 5 bits of each character.
/// [hrp] must be lowercase.
int _polymodHrp(String hrp) {
  final int n = hrp.length;
  int i, chk = 1;
  for (i = 0; i < n; i++) {
    chk = _polymod(chk, hrp.codeUnitAt(i) >>> 5);
  }
  chk = _polymod(chk, 0);
  for (i = 0; i < n; i++) {
    chk = _polymod(chk, hrp.codeUnitAt(i) & 31);
  }
  return chk;
}

/// Returns [hrp] in lowercase, or throws an [ArgumentError] if it is empty or
/// has a character outside `!` (33) to `~` (126).
String _checkHrp(String hrp) {
  final int n = hrp.length;
  int i, c;
  if (n == 0) {
    throw ArgumentError.value(hrp, 'hrp', 'must not be empty');
  }
  for (i = 0; i < n; i++) {
    c = hrp.codeUnitAt(i);
    if (c < 33 || c > 126) {
      throw ArgumentError.value(hrp, 'hrp', 'invalid character $c at $i');
    }
  }
  return hrp.toLowerCase();
}

/// Writes [hrp], `1`, the 5-bit [words], and the checksum for [constant].
// In range: [out] holds the [n] characters written, and each word and
// checksum digit is below 32, the length of the table: a word is checked
// first, and a digit is masked.
@pragma('vm:unsafe:no-bounds-checks')
String _encode(String hrp, List<int> words, int constant, int limit) {
  final h = _checkHrp(hrp);
  final int hn = h.length, wn = words.length, n = hn + 1 + wn + 6;
  int i, w, chk;
  if (n > limit) {
    throw ArgumentError.value(
        wn, 'words', 'too long: $n characters, above $limit');
  }
  final out = Uint8List(n);
  for (i = 0; i < hn; i++) {
    out[i] = h.codeUnitAt(i);
  }
  out[hn] = 0x31; // '1'
  chk = _polymodHrp(h);
  for (i = 0; i < wn; i++) {
    w = words[i];
    if (w < 0 || w > 31) {
      throw ArgumentError('not a 5-bit value', 'words[$i]');
    }
    chk = _polymod(chk, w);
    out[hn + 1 + i] = _bech32Encoding[w];
  }
  for (i = 0; i < 6; i++) {
    chk = _polymod(chk, 0);
  }
  chk ^= constant;
  for (i = 0; i < 6; i++) {
    out[n - 6 + i] = _bech32Encoding[(chk >>> (25 - 5 * i)) & 31];
  }
  return String.fromCharCodes(out);
}

/// A Bech32 string split into its parts, before the checksum is compared.
///
/// - `hrp`: the human-readable part, in lowercase.
/// - `words`: the data part without the checksum, as 5-bit values.
/// - `residue`: the checksum state over the whole string: the constant of the
///   variant it was written with, if it is valid.
typedef _Parsed = ({String hrp, Uint8List words, int residue});

/// Checks the format of [input] (length, characters, case, separator) and
/// computes its checksum state.
///
/// Throws a [FormatException] if the format is not valid.
// In range: a code indexes the table only once it is below its length, and
// [words] holds the data characters: index `i - sep - 1` for `i < n - 6`.
@pragma('vm:unsafe:no-bounds-checks')
_Parsed _parse(String input, int limit) {
  final int n = input.length;
  int i, c, w, sep = -1, lower = 0, upper = 0, chk;
  if (n > limit) {
    throw FormatException('Invalid length $n: above $limit');
  }
  for (i = 0; i < n; i++) {
    c = input.codeUnitAt(i);
    if (c < 33 || c > 126) {
      throw FormatException('Invalid character at $i');
    }
    if (c >= 0x61 && c <= 0x7a) {
      lower = 1;
    } else if (c >= 0x41 && c <= 0x5a) {
      upper = 1;
    } else if (c == 0x31) {
      sep = i;
    }
  }
  if (lower & upper != 0) {
    throw FormatException('Invalid case: both lowercase and uppercase');
  }
  if (sep < 0) {
    throw FormatException('Missing separator 1');
  }
  if (sep == 0) {
    throw FormatException('Empty human-readable part');
  }
  if (n - sep - 1 < 6) {
    throw FormatException('Invalid checksum: shorter than 6 characters');
  }
  final hrp = input.substring(0, sep).toLowerCase();
  final words = Uint8List(n - sep - 7);
  chk = _polymodHrp(hrp);
  for (i = sep + 1; i < n; i++) {
    c = input.codeUnitAt(i);
    w = c < _bech32Decoding.length ? _bech32Decoding[c] : -1;
    if (w < 0) {
      throw FormatException('Invalid character at $i');
    }
    chk = _polymod(chk, w);
    if (i < n - 6) {
      words[i - sep - 1] = w;
    }
  }
  return (hrp: hrp, words: words, residue: chk);
}

/// Regroups bytes into 5-bit values, padding the last one with zero bits.
// In range: every caller sizes [out] as [offset] plus `_wordCount(n)`: a
// value per 5 bits, and one for the last partial value.
@pragma('vm:unsafe:no-bounds-checks')
Uint8List _toWords(List<int> bytes, int offset, Uint8List out) {
  final int n = bytes.length;
  int i, acc = 0, bits = 0, p = offset;
  for (i = 0; i < n; i++) {
    acc = ((acc << 8) | (bytes[i] & 0xFF)) & 0xFFF;
    bits += 8;
    while (bits >= 5) {
      bits -= 5;
      out[p++] = (acc >>> bits) & 31;
    }
  }
  if (bits > 0) {
    out[p] = (acc << (5 - bits)) & 31;
  }
  return out;
}

/// The number of 5-bit values that hold [n] bytes.
@pragma('vm:prefer-inline')
int _wordCount(int n) => (n * 8 + 4) ~/ 5;

/// Regroups 5-bit values from [offset] of [words] into bytes, as BIP-173
/// requires: the padding is at most 4 bits, and zero.
///
/// Throws a [FormatException] otherwise, or if a value is not 5 bits.
// In range: every caller passes an [offset] of at most the length, and
// [out] holds a byte per 8 bits of the values after it.
@pragma('vm:unsafe:no-bounds-checks')
Uint8List _toBytes(List<int> words, int offset) {
  final int n = words.length;
  int i, w, acc = 0, bits = 0, p = 0;
  final out = Uint8List((n - offset) * 5 ~/ 8);
  for (i = offset; i < n; i++) {
    w = words[i];
    if (w < 0 || w > 31) {
      throw FormatException('Invalid value at $i: not 5 bits');
    }
    acc = ((acc << 5) | w) & 0x1FFF;
    bits += 5;
    if (bits >= 8) {
      bits -= 8;
      out[p++] = acc >>> bits;
    }
  }
  if (bits > 4) {
    throw FormatException('Invalid padding: $bits bits');
  }
  if ((acc & ((1 << bits) - 1)) != 0) {
    throw FormatException('Invalid padding: not zero');
  }
  return out;
}

// ========================================================
// Bech32 Codec
// ========================================================

/// The parts of a [Bech32][bip173] string: a human-readable part ([hrp]) and
/// the data part as 5-bit [words], without the checksum.
///
/// [bip173]: https://github.com/bitcoin/bips/blob/master/bip-0173.mediawiki
///
/// {@category Addresses and identifiers}
class Bech32Data {
  /// The human-readable part, such as `bc`, `lnbc` or `npub`. A decoded one
  /// is in lowercase.
  final String hrp;

  /// The data part as 5-bit values (0 to 31), without the checksum.
  final List<int> words;

  /// Creates a [Bech32Data] from the human-readable part [hrp] and the data
  /// part as 5-bit [words].
  ///
  /// The values are checked when the data is encoded.
  const Bech32Data(this.hrp, this.words);

  /// Creates a [Bech32Data] whose data part holds the 8-bit [bytes], regrouped
  /// into 5-bit words; the last word is padded with zero bits. This is how
  /// Nostr (NIP-19) keys, for example, put their bytes in Bech32.
  ///
  /// Only the low 8 bits of each element of [bytes] are used.
  factory Bech32Data.fromBytes(String hrp, List<int> bytes) =>
      Bech32Data(hrp, _toWords(bytes, 0, Uint8List(_wordCount(bytes.length))));

  /// The data part regrouped from 5-bit words into 8-bit bytes: the inverse
  /// of [Bech32Data.fromBytes].
  ///
  /// Throws:
  /// - [FormatException] if a word is not 5 bits, or the padding left over is
  ///   longer than 4 bits or not zero, as BIP-173 requires.
  Uint8List get bytes => _toBytes(words, 0);
}

class _Bech32Encoder extends Converter<Bech32Data, String> {
  final int constant;
  final int limit;

  const _Bech32Encoder(this.constant, this.limit);

  /// Throws:
  /// - [ArgumentError] if the human-readable part is empty or has a character
  ///   outside `!` to `~`, a word is not 5 bits, or the result would be
  ///   longer than the limit of the codec.
  @override
  String convert(Bech32Data input) =>
      _encode(input.hrp, input.words, constant, limit);
}

class _Bech32Decoder extends Converter<String, Bech32Data> {
  final int constant;
  final int limit;

  const _Bech32Decoder(this.constant, this.limit);

  /// Throws:
  /// - [FormatException] if the [input] is longer than the limit of the codec,
  ///   has a character outside the alphabet, mixes cases, has no separator or
  ///   an empty human-readable part, or its checksum is not valid for the
  ///   variant of the codec.
  @override
  Bech32Data convert(String input) {
    final p = _parse(input, limit);
    if (p.residue != constant) {
      throw FormatException('Invalid checksum');
    }
    return Bech32Data(p.hrp, p.words);
  }
}

/// Encodes [Bech32Data] as a Bech32 or Bech32m string, and decodes it back.
///
/// A Bech32 string is a human-readable part, the separator `1`, and a data
/// part of 5-bit values written with the alphabet below, ending in a
/// 6-character checksum:
/// ```
/// qpzry9x8gf2tvdw0s3jn54khce6mua7l
/// ```
///
/// The output is lowercase. Decoding accepts all-uppercase input too, but not
/// mixed case, and returns the human-readable part in lowercase. The
/// instances differ in the checksum constant and the length limit:
/// [bech32] ([BIP-173][bip173]), [bech32m] ([BIP-350][bip350]), and
/// [lightning]. For SegWit addresses, use [SegwitCodec], which chooses the
/// variant from the witness version.
///
/// [bip173]: https://github.com/bitcoin/bips/blob/master/bip-0173.mediawiki
/// [bip350]: https://github.com/bitcoin/bips/blob/master/bip-0350.mediawiki
///
/// {@category Addresses and identifiers}
final class Bech32Codec extends Codec<Bech32Data, String> {
  @override
  final Converter<Bech32Data, String> encoder;

  @override
  final Converter<String, Bech32Data> decoder;

  const Bech32Codec._({
    required this.encoder,
    required this.decoder,
  });

  /// Codec instance for Bech32 as defined in [BIP-173][bip173], with the
  /// checksum constant `1` and strings of at most 90 characters. Nostr
  /// (NIP-19) keys use it.
  ///
  /// Its checksum has a weakness, which [BIP-350][bip350] fixes with
  /// [bech32m]: when the last character is `p`, inserting or deleting `q`
  /// characters just before it keeps the checksum valid. Use [bech32m] for a
  /// new format, and check the length of the decoded data.
  ///
  /// [bip173]: https://github.com/bitcoin/bips/blob/master/bip-0173.mediawiki
  /// [bip350]: https://github.com/bitcoin/bips/blob/master/bip-0350.mediawiki
  static const Bech32Codec bech32 = Bech32Codec._(
    encoder: _Bech32Encoder(_bech32Constant, _maxLength),
    decoder: _Bech32Decoder(_bech32Constant, _maxLength),
  );

  /// Codec instance for Bech32m as defined in [BIP-350][bip350], with the
  /// checksum constant `0x2bc830a3` and strings of at most 90 characters.
  ///
  /// [bip350]: https://github.com/bitcoin/bips/blob/master/bip-0350.mediawiki
  static const Bech32Codec bech32m = Bech32Codec._(
    encoder: _Bech32Encoder(_bech32mConstant, _maxLength),
    decoder: _Bech32Decoder(_bech32mConstant, _maxLength),
  );

  /// Codec instance for Bech32 without the 90-character limit, as Lightning
  /// invoices ([BOLT 11][bolt11]) use it.
  ///
  /// The checksum is only guaranteed to detect up to 4 errors in strings of
  /// at most 90 characters; beyond that it still catches most of them.
  ///
  /// [bolt11]: https://github.com/lightning/bolts/blob/master/11-payment-encoding.md
  static const Bech32Codec lightning = Bech32Codec._(
    encoder: _Bech32Encoder(_bech32Constant, -1 >>> 1),
    decoder: _Bech32Decoder(_bech32Constant, -1 >>> 1),
  );
}

// ========================================================
// SegWit Address Codec
// ========================================================

/// A SegWit address ([BIP-173][bip173], [BIP-350][bip350]): a network
/// prefix ([hrp]), a witness [version], and a witness [program].
///
/// [bip173]: https://github.com/bitcoin/bips/blob/master/bip-0173.mediawiki
/// [bip350]: https://github.com/bitcoin/bips/blob/master/bip-0350.mediawiki
///
/// {@category Addresses and identifiers}
class SegwitAddress {
  /// The human-readable part: `bc` for Bitcoin mainnet, `tb` for testnet. A
  /// decoded one is in lowercase.
  final String hrp;

  /// The witness version, 0 to 16. Version 0 is P2WPKH and P2WSH, version 1
  /// is Taproot.
  final int version;

  /// The witness program: 2 to 40 bytes, and for version 0, 20 or 32 bytes.
  final List<int> program;

  /// Creates a [SegwitAddress] from its network prefix [hrp], witness
  /// [version], and witness [program].
  ///
  /// The values are checked when the address is encoded.
  const SegwitAddress(this.hrp, this.version, this.program);
}

/// Throws a [FormatException] with [message], or an [ArgumentError] for
/// [name] if [encoding].
Never _invalid(bool encoding, String name, Object? value, String message) {
  if (encoding) {
    throw ArgumentError.value(value, name, message);
  }
  throw FormatException('Invalid $name: $message');
}

/// Checks the witness [version] and program [length], BIP-141.
void _checkWitness(int version, int length, bool encoding) {
  if (version < 0 || version > 16) {
    _invalid(encoding, 'version', version, 'not between 0 and 16');
  }
  if (length < 2 || length > 40) {
    _invalid(encoding, 'program', length, 'length not between 2 and 40');
  }
  if (version == 0 && length != 20 && length != 32) {
    _invalid(encoding, 'program', length, 'length not 20 or 32 for version 0');
  }
}

class _SegwitEncoder extends Converter<SegwitAddress, String> {
  const _SegwitEncoder();

  /// Throws:
  /// - [ArgumentError] if the version is not 0 to 16, the program length is
  ///   not valid for it, or the human-readable part is not valid.
  @override
  String convert(SegwitAddress input) {
    final int version = input.version;
    final program = input.program;
    _checkWitness(version, program.length, true);
    final words = Uint8List(1 + _wordCount(program.length));
    words[0] = version;
    _toWords(program, 1, words);
    return _encode(input.hrp, words,
        version == 0 ? _bech32Constant : _bech32mConstant, _maxLength);
  }
}

class _SegwitDecoder extends Converter<String, SegwitAddress> {
  const _SegwitDecoder();

  /// Throws:
  /// - [FormatException] if the [input] is not a valid Bech32 string, its
  ///   checksum does not match the variant its version needs (Bech32 for
  ///   version 0, Bech32m for later ones), or its version, program or
  ///   padding is not valid.
  @override
  SegwitAddress convert(String input) {
    final p = _parse(input, _maxLength);
    final words = p.words;
    if (words.isEmpty) {
      throw FormatException('Invalid data: empty');
    }
    final int version = words[0];
    final int want = version == 0 ? _bech32Constant : _bech32mConstant;
    if (p.residue != want) {
      throw FormatException('Invalid checksum for version $version');
    }
    final program = _toBytes(words, 1);
    _checkWitness(version, program.length, false);
    return SegwitAddress(p.hrp, version, program);
  }
}

/// Encodes a [SegwitAddress] as a Bitcoin SegWit address, and decodes it back,
/// as [BIP-173][bip173] and [BIP-350][bip350] describe.
///
/// Version 0 addresses use the Bech32 checksum, and later versions (Taproot
/// is version 1) use Bech32m; decoding rejects the other one.
///
/// [bip173]: https://github.com/bitcoin/bips/blob/master/bip-0173.mediawiki
/// [bip350]: https://github.com/bitcoin/bips/blob/master/bip-0350.mediawiki
///
/// {@category Addresses and identifiers}
final class SegwitCodec extends Codec<SegwitAddress, String> {
  @override
  final Converter<SegwitAddress, String> encoder;

  @override
  final Converter<String, SegwitAddress> decoder;

  const SegwitCodec._({
    required this.encoder,
    required this.decoder,
  });

  /// Codec instance for SegWit addresses of every witness version, as
  /// [BIP-173][bip173] and [BIP-350][bip350] describe.
  ///
  /// [bip173]: https://github.com/bitcoin/bips/blob/master/bip-0173.mediawiki
  /// [bip350]: https://github.com/bitcoin/bips/blob/master/bip-0350.mediawiki
  static const SegwitCodec standard = SegwitCodec._(
    encoder: _SegwitEncoder(),
    decoder: _SegwitDecoder(),
  );
}
