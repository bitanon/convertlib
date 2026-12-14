// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'codecs/bech32.dart';

@pragma('vm:prefer-inline')
Bech32Codec _codecFromParameters({bool m = false}) =>
    m ? Bech32Codec.bech32m : Bech32Codec.bech32;

/// Encodes 8-bit [data] as a Bech32 string with the human-readable part
/// [hrp].
///
/// The bytes are regrouped into 5-bit words, and the last word is padded with
/// zero bits, as Nostr (NIP-19) keys do. To write 5-bit words directly, pass a
/// [Bech32Data] to the `encoder` of a [Bech32Codec].
///
/// Parameters:
/// - [hrp] is the human-readable part, such as `npub`. It is written in
///   lowercase.
/// - [data] is a sequence of 8-bit integers. Only the low 8 bits of each
///   element are used.
/// - If [m] is true, the checksum is Bech32m ([Bech32Codec.bech32m]) instead
///   of Bech32 ([Bech32Codec.bech32]). Use it for a new format: a Bech32
///   checksum stays valid when `q` characters are inserted before a final
///   `p`.
/// - [codec] overrides [m] when given.
///
/// Throws:
/// - [ArgumentError] if [hrp] is empty or has a character outside `!` to `~`,
///   or the result would be longer than the limit of the codec (90
///   characters, except for [Bech32Codec.lightning]).
///
/// {@category Addresses and identifiers}
String toBech32(
  String hrp,
  List<int> data, {
  bool m = false,
  Bech32Codec? codec,
}) {
  codec ??= _codecFromParameters(m: m);
  return codec.encoder.convert(Bech32Data.fromBytes(hrp, data));
}

/// Decodes a Bech32 string into its human-readable part and 5-bit words.
///
/// Use [Bech32Data.bytes] for the data part as 8-bit bytes.
///
/// Parameters:
/// - [input] is the Bech32 string, in lowercase or uppercase.
/// - If [m] is true, the checksum must be Bech32m ([Bech32Codec.bech32m])
///   instead of Bech32 ([Bech32Codec.bech32]).
/// - [codec] overrides [m] when given.
///
/// Throws:
/// - [FormatException] if [input] is longer than the limit of the codec, has
///   a character outside the alphabet, mixes cases, has no separator `1` or
///   an empty human-readable part, or its checksum is not valid.
///
/// {@category Addresses and identifiers}
Bech32Data fromBech32(
  String input, {
  bool m = false,
  Bech32Codec? codec,
}) {
  codec ??= _codecFromParameters(m: m);
  return codec.decoder.convert(input);
}

/// Decodes a Bech32 string, returning `null` instead of throwing when the
/// [input] is not valid.
///
/// This is the non-throwing counterpart of [fromBech32]. See [fromBech32] for
/// the meaning of [m] and [codec].
///
/// {@category Addresses and identifiers}
Bech32Data? tryFromBech32(
  String input, {
  bool m = false,
  Bech32Codec? codec,
}) {
  try {
    return fromBech32(input, m: m, codec: codec);
  } on FormatException {
    return null;
  }
}

/// Encodes a witness [version] and [program] as a SegWit address.
///
/// Version 0 is written with the Bech32 checksum, and later versions (such as
/// Taproot, version 1) with Bech32m.
///
/// Parameters:
/// - [hrp] is the network prefix: `bc` for Bitcoin mainnet, `tb` for testnet.
/// - [version] is the witness version, 0 to 16.
/// - [program] is the witness program: 2 to 40 bytes, and 20 or 32 bytes for
///   version 0.
/// - [codec] is the [SegwitCodec] to use. Default: [SegwitCodec.standard].
///
/// Throws:
/// - [ArgumentError] if the [version] or the length of the [program] is not
///   valid, or [hrp] is not a valid human-readable part.
///
/// {@category Addresses and identifiers}
String toSegwitAddress(
  String hrp,
  int version,
  List<int> program, {
  SegwitCodec codec = SegwitCodec.standard,
}) =>
    codec.encoder.convert(SegwitAddress(hrp, version, program));

/// Decodes a SegWit address into its network prefix, witness version and
/// witness program.
///
/// Parameters:
/// - [address] is the address, in lowercase or uppercase.
/// - [hrp], if given, is the network prefix the address must have, such as
///   `bc`.
/// - [codec] is the [SegwitCodec] to use. Default: [SegwitCodec.standard].
///
/// Throws:
/// - [FormatException] if [address] is not a valid Bech32 string, has a
///   network prefix other than [hrp], uses the checksum of the wrong variant
///   for its version, or its version, program length or padding is not
///   valid.
///
/// {@category Addresses and identifiers}
SegwitAddress fromSegwitAddress(
  String address, {
  String? hrp,
  SegwitCodec codec = SegwitCodec.standard,
}) {
  final result = codec.decoder.convert(address);
  if (hrp != null && result.hrp != hrp.toLowerCase()) {
    throw FormatException('Invalid human-readable part');
  }
  return result;
}

/// Decodes a SegWit address, returning `null` instead of throwing when the
/// [address] is not valid.
///
/// This is the non-throwing counterpart of [fromSegwitAddress]. See
/// [fromSegwitAddress] for the meaning of [hrp] and [codec].
///
/// {@category Addresses and identifiers}
SegwitAddress? tryFromSegwitAddress(
  String address, {
  String? hrp,
  SegwitCodec codec = SegwitCodec.standard,
}) {
  try {
    return fromSegwitAddress(address, hrp: hrp, codec: codec);
  } on FormatException {
    return null;
  }
}
