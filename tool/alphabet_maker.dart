// Generates the forward (encode) and reverse (decode) alphabet lookup tables
// used by the codecs.
//
// Add a section to main(), using encoding() and decoding() for complete
// declarations, then run: dart run tool/alphabet_maker.dart
// The output is ready to paste: no trailing spaces, and the first row ends
// with `//` so that `dart format` keeps one row per line. Afterwards, comment
// the section out like the others so the table stays regenerable.

import 'dart:io';

// Prints [items] as the rows of a list literal, [n] per row.
void show(List<String> items, int n) {
  for (var i = 0; i < items.length; i += n) {
    final end = i + n < items.length ? i + n : items.length;
    stdout.write("\n  ${items.sublist(i, end).join(", ")},");
    if (i == 0) {
      stdout.write(" //");
    }
  }
  stdout.write("\n");
}

// Prints `const <name> = <int>[...];`: the ASCII code of each character of
// [alphabet], indexed by its value.
void encoding(String name, String alphabet) {
  stdout.write("const $name = <int>[");
  fwd(alphabet);
  stdout.write("];\n");
}

// Prints `const <name> = <int>[...];`: the value of each character, indexed
// by its ASCII code, or `__` (-1) if it is not in any of the [alphabets]. See
// rev() for [alias] and [length].
void decoding(
  String name,
  List<String> alphabets, [
  Map<String, int> alias = const {},
  int length = 0,
]) {
  stdout.write("const $name = <int>[");
  rev(alphabets, alias, length);
  stdout.write("];\n");
}

// Prints the reverse table of the [merge] alphabets. [alias] maps more
// characters to values. The table has at least [length] entries, so a
// decoder can bound its index by a power of two instead of the last
// character.
void rev(
  List<String> merge, [
  Map<String, int> alias = const {},
  int length = 0,
]) {
  var v = List.filled(length, -1, growable: true);
  void put(int c, int value) {
    while (c >= v.length) {
      v.addAll(List.filled(19, -1));
    }
    v[c] = value;
  }

  for (var s in merge) {
    var chars = s.codeUnits;
    for (var i = 0; i < chars.length; i++) {
      put(chars[i], i);
    }
  }
  alias.forEach((ch, value) => put(ch.codeUnitAt(0), value));
  show([
    for (var x in v) x < 0 ? "__" : x.toString().padLeft(2, "0"),
  ], 19);
}

void fwd(String s) {
  show([
    for (var x in s.codeUnits) "0x${x.toRadixString(16)}",
  ], 8);
}

void main() {
  // stdout.write("const _base32EncodingHexUpper = <int>[");
  // fwd("0123456789ABCDEFGHIJKLMNOPQRSTUV");
  // stdout.write("];\n");
  // stdout.write("const _base32EncodingHexLower = <int>[");
  // fwd("0123456789abcdefghijklmnopqrstuv");
  // stdout.write("];\n");
  // stdout.write("const _base32DecodingHex = <int>[");
  // rev(["0123456789ABCDEFGHIJKLMNOPQRSTUV", "0123456789abcdefghijklmnopqrstuv"]);
  // stdout.write("];\n");

  // stdout.write("const _base32EncodingCrockford = <int>[");
  // fwd("0123456789ABCDEFGHJKMNPQRSTVWXYZ");
  // stdout.write("];\n");
  // stdout.write("const _base32DecodingCrockford = <int>[");
  // rev(
  //   [
  //     "0123456789ABCDEFGHJKMNPQRSTVWXYZ",
  //     "0123456789abcdefghjkmnpqrstvwxyz",
  //   ],
  //   // Crockford decoders accept lowercase and substitute the ambiguous
  //   // letters: I/i/L/l -> 1 and O/o -> 0. The letter U is not decoded.
  //   {"I": 1, "i": 1, "L": 1, "l": 1, "O": 0, "o": 0},
  // );
  // stdout.write("];\n");

  // stdout.write("const _base32EncodingGeoHash = <int>[");
  // fwd("0123456789bcdefghjkmnpqrstuvwxyz");
  // stdout.write("];\n");
  // stdout.write("const _base32DecodingGeoHash = <int>[");
  // rev(["0123456789bcdefghjkmnpqrstuvwxyz"]);
  // stdout.write("];\n");

  // stdout.write("const _base32EncodingZ = <int>[");
  // fwd("ybndrfg8ejkmcpqxot1uwisza345h769");
  // stdout.write("];\n");
  // stdout.write("const _base32DecodingZ = <int>[");
  // rev(["ybndrfg8ejkmcpqxot1uwisza345h769"]);
  // stdout.write("];\n");

  // stdout.write("const _base32EncodingWordSafe = <int>[");
  // fwd("23456789CFGHJMPQRVWXcfghjmpqrvwx");
  // stdout.write("];\n");
  // stdout.write("const _base32DecodingWordSafe = <int>[");
  // rev(["23456789CFGHJMPQRVWXcfghjmpqrvwx"]);
  // stdout.write("];\n");

  // stdout.write("const _base64EncodingBcrypt = <int>[");
  // fwd("./ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789");
  // stdout.write("];\n");
  // stdout.write("const _base64DecodingBcrypt = <int>[");
  // rev(["./ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789"]);
  // stdout.write("];\n");

  // const bitcoin = "123456789ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz";
  // encoding("_base58EncodingBitcoin", bitcoin);
  // decoding("_base58DecodingBitcoin", [bitcoin]);
  // const flickr = "123456789abcdefghijkmnopqrstuvwxyzABCDEFGHJKLMNPQRSTUVWXYZ";
  // encoding("_base58EncodingFlickr", flickr);
  // decoding("_base58DecodingFlickr", [flickr]);
  // const ripple = "rpshnaf39wBUDNEGHJKLM4PQRST7VWXYZ2bcdeCg65jkm8oFqi1tuvAxyz";
  // encoding("_base58EncodingRipple", ripple);
  // decoding("_base58DecodingRipple", [ripple]);

  // const base36Lower = "0123456789abcdefghijklmnopqrstuvwxyz";
  // const base36Upper = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ";
  // encoding("_base36EncodingLower", base36Lower);
  // encoding("_base36EncodingUpper", base36Upper);
  // decoding("_base36Decoding", [base36Lower, base36Upper]);
  // const base62 =
  //     "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz";
  // const base62LowerFirst =
  //     "0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ";
  // encoding("_base62EncodingStandard", base62);
  // decoding("_base62DecodingStandard", [base62]);
  // encoding("_base62EncodingLowerFirst", base62LowerFirst);
  // decoding("_base62DecodingLowerFirst", [base62LowerFirst]);

  // Ascii85 is the 85 characters from `!` (33) to `u` (117).
  // final ascii85 = String.fromCharCodes(List.generate(85, (i) => 33 + i));
  // encoding("_base85EncodingAscii85", ascii85);
  // decoding("_base85DecodingAscii85", [ascii85]);
  // const z85 =
  //     r"0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ.-:+=^!/*?&<>()[]{}@%$#";
  // encoding("_base85EncodingZ85", z85);
  // decoding("_base85DecodingZ85", [z85]);
  // const rfc1924 =
  //     r"0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz!#$%&()*+-;<=>?@^_`{|}~";
  // encoding("_base85EncodingRfc1924", rfc1924);
  // decoding("_base85DecodingRfc1924", [rfc1924]);

  // RFC 9285: the 45 characters of the QR code alphanumeric mode.
  // const base45 = r"0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ $%*+-./:";
  // encoding("_base45Encoding", base45);
  // decoding("_base45Decoding", [base45]);

  // BIP-173: Bech32 and Bech32m. Decoding accepts both cases; the codec
  // rejects mixed case itself.
  // const bech32Lower = "qpzry9x8gf2tvdw0s3jn54khce6mua7l";
  // const bech32Upper = "QPZRY9X8GF2TVDW0S3JN54KHCE6MUA7L";
  // encoding("_bech32Encoding", bech32Lower);
  // decoding("_bech32Decoding", [bech32Lower, bech32Upper]);

  // RFC 3492: the Punycode digits 0 to 35. Decoding accepts both cases.
  // const punycodeLower = "abcdefghijklmnopqrstuvwxyz0123456789";
  // const punycodeUpper = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789";
  // encoding("_punycodeEncoding", punycodeLower);
  // decoding("_punycodeDecoding", [punycodeLower, punycodeUpper]);

  // RFC 3986, section 2.1: the uppercase hexadecimal digits of a
  // percent-encoded octet. Decoding accepts both cases.
  // const hexUpper = "0123456789ABCDEF";
  // encoding("_percentHexEncoding", hexUpper);
  // decoding("_percentHexDecoding", [hexUpper, hexUpper.toLowerCase()]);
  // The characters each Percent codec writes as they are: a value of 0 or
  // more. RFC 3986 section 2.3 unreserved, and `Uri.encodeComponent`, which
  // also keeps `!'()*`.
  // const unreserved =
  //     "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~";
  // decoding("_percentUnreservedStandard", [unreserved]);
  // decoding("_percentUnreservedComponent", ["$unreserved!'()*"]);

  // RFC 3501, section 5.1.3: the modified Base-64 of IMAP mailbox names, with
  // `,` in place of `/`.
  // const imap =
  //     "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+,";
  // encoding("_base64EncodingImap", imap);
  // decoding("_base64DecodingImap", [imap]);

  // RFC 2045, section 6.8: MIME decoding ignores every character outside the
  // RFC 4648 alphabet, so `-` and `_` of the URL-safe alphabet are not decoded.
  // const mime =
  //     "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/";
  // decoding("_base64DecodingMime", [mime]);

  // RFC 2045, section 6.7: the uppercase hexadecimal digits of a
  // quoted-printable escape. Decoding accepts both cases. RFC 2047, section
  // 5 (3): the characters a Q-encoded word may have as they are in any
  // header position, a value of 0 or more.
  // const qpHex = "0123456789ABCDEF";
  // encoding("_qpHexEncoding", qpHex);
  // decoding("_qpHexDecoding", [qpHex, qpHex.toLowerCase()]);
  // decoding("_qpHeaderSafe", [
  //   "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789!*+-/",
  // ]);

  // Base-16: both cases, in 128 entries so that one `(a | b) < 0x80` check
  // bounds the lookups of two characters.
  // const hexLower = "0123456789abcdef";
  // decoding("_base16Decoding", [hexLower, hexLower.toUpperCase()], {}, 128);

  // Multibase: the octal of `base8`, in 3-bit groups from the start as in
  // RFC 4648, and the decimal digits of `base10`.
  // const octal = "01234567";
  // const decimal = "0123456789";
  // encoding("_base8Encoding", octal);
  // decoding("_base8Decoding", [octal]);
  // encoding("_base10Encoding", decimal);
  // decoding("_base10Decoding", [decimal]);

  // RFC 7468: the Base-64 of a PEM block in the alphabet of RFC 4648, with
  // values of 64 and more for what the decoder acts on: 64 for white space
  // (HT, LF, VT, FF, CR, SP), 65 for `=` and 66 for `-`. It has 128 entries
  // so that one `(a | b | c | d) < 0x80` check bounds four lookups.
  // const pem =
  //     "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/";
  // decoding(
  //   "_pemDecoding",
  //   [pem],
  //   {
  //     "\t": 64, "\n": 64, "\v": 64, "\f": 64, "\r": 64, " ": 64, //
  //     "=": 65, "-": 66,
  //   },
  //   128,
  // );
}
