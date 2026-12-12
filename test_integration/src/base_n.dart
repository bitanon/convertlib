import 'package:convertlib/convertlib.dart';

import 'codec_api.dart';
import 'harness.dart';

Future<void> baseN() async {
  section('Base-N');
  functionsApi('binary',
      to: toBinary,
      from: fromBinary,
      tryFrom: tryFromBinary,
      toBytes: toBinaryBytes,
      invalid: '012');
  functionsApi('octal',
      to: toOctal,
      from: fromOctal,
      tryFrom: tryFromOctal,
      toBytes: toOctalBytes,
      invalid: '89');
  functionsApi('hex',
      to: toHex,
      from: fromHex,
      tryFrom: tryFromHex,
      toBytes: toHexBytes,
      invalid: 'zz');
  functionsApi('hex upper',
      to: (x) => toHex(x, upper: true),
      from: fromHex,
      tryFrom: tryFromHex,
      toBytes: (x) => toHexBytes(x, upper: true));
  functionsApi('base32',
      to: toBase32,
      from: fromBase32,
      tryFrom: tryFromBase32,
      toBytes: toBase32Bytes,
      invalid: '1!');
  functionsApi('base32 lower, no padding',
      to: (x) => toBase32(x, lower: true, padding: false),
      from: (s) => fromBase32(s, padding: false),
      tryFrom: (s) => tryFromBase32(s, padding: false),
      toBytes: (x) => toBase32Bytes(x, lower: true, padding: false));
  functionsApi('base36',
      to: toBase36,
      from: fromBase36,
      tryFrom: tryFromBase36,
      toBytes: toBase36Bytes,
      invalid: 'a-b');
  functionsApi('base36 upper',
      to: (x) => toBase36(x, upper: true),
      from: fromBase36,
      tryFrom: tryFromBase36,
      toBytes: (x) => toBase36Bytes(x, upper: true));
  functionsApi('base45',
      to: toBase45,
      from: fromBase45,
      tryFrom: tryFromBase45,
      toBytes: toBase45Bytes,
      invalid: 'GGW');
  functionsApi('base58',
      to: toBase58,
      from: fromBase58,
      tryFrom: tryFromBase58,
      toBytes: toBase58Bytes,
      invalid: '0OIl');
  functionsApi('base62',
      to: toBase62,
      from: fromBase62,
      tryFrom: tryFromBase62,
      toBytes: toBase62Bytes,
      invalid: 'a_b');
  functionsApi('base62 lowerFirst',
      to: (x) => toBase62(x, lowerFirst: true),
      from: (s) => fromBase62(s, lowerFirst: true),
      tryFrom: (s) => tryFromBase62(s, lowerFirst: true),
      toBytes: (x) => toBase62Bytes(x, lowerFirst: true));
  functionsApi('base64',
      to: toBase64,
      from: fromBase64,
      tryFrom: tryFromBase64,
      toBytes: toBase64Bytes,
      invalid: 'a');
  functionsApi('base64url, no padding',
      to: (x) => toBase64(x, url: true, padding: false),
      from: (s) => fromBase64(s, padding: false),
      tryFrom: (s) => tryFromBase64(s, padding: false),
      toBytes: (x) => toBase64Bytes(x, url: true, padding: false));
  functionsApi('base85',
      to: toBase85,
      from: fromBase85,
      tryFrom: tryFromBase85,
      toBytes: toBase85Bytes,
      invalid: 'v');

  // every named codec, through the codec API and the `codec:` override
  final codecs = <String, (IterableCodec, bool)>{
    'Base2Codec.standard': (Base2Codec.standard, true),
    'Base8Codec.standard': (Base8Codec.standard, true),
    'Base16Codec.upper': (Base16Codec.upper, true),
    'Base16Codec.lower': (Base16Codec.lower, true),
    'Base32Codec.standard': (Base32Codec.standard, true),
    'Base32Codec.standardNoPadding': (Base32Codec.standardNoPadding, true),
    'Base32Codec.lowercase': (Base32Codec.lowercase, true),
    'Base32Codec.lowercaseNoPadding': (Base32Codec.lowercaseNoPadding, true),
    'Base32Codec.hex': (Base32Codec.hex, true),
    'Base32Codec.hexLower': (Base32Codec.hexLower, true),
    'Base32Codec.crockford': (Base32Codec.crockford, true),
    'Base32Codec.geohash': (Base32Codec.geohash, true),
    'Base32Codec.z': (Base32Codec.z, true),
    'Base32Codec.wordSafe': (Base32Codec.wordSafe, true),
    'Base36Codec.standard': (Base36Codec.standard, false),
    'Base36Codec.upper': (Base36Codec.upper, false),
    'Base45Codec.standard': (Base45Codec.standard, true),
    'Base58Codec.standard': (Base58Codec.standard, false),
    'Base58Codec.flickr': (Base58Codec.flickr, false),
    'Base58Codec.ripple': (Base58Codec.ripple, false),
    'Base62Codec.standard': (Base62Codec.standard, false),
    'Base62Codec.lowerFirst': (Base62Codec.lowerFirst, false),
    'Base64Codec.standard': (Base64Codec.standard, true),
    'Base64Codec.standardNoPadding': (Base64Codec.standardNoPadding, true),
    'Base64Codec.urlSafe': (Base64Codec.urlSafe, true),
    'Base64Codec.urlSafeNoPadding': (Base64Codec.urlSafeNoPadding, true),
    'Base64Codec.bcrypt': (Base64Codec.bcrypt, true),
    'Base64Codec.imap': (Base64Codec.imap, true),
    'Base64Codec.mime': (Base64Codec.mime, true),
    'Base64Codec.pem': (Base64Codec.pem, true),
    'Base64Codec.wrapped': (Base64Codec.wrapped(20, lineSeparator: '\n'), true),
    'Base85Codec.standard': (Base85Codec.standard, true),
    'Base85Codec.git': (Base85Codec.git, true),
  };
  for (final e in codecs.entries) {
    final (codec, chunked) = e.value;
    await codecApi(e.key, codec, data, chunked: chunked);
  }
  // Z85 takes whole 4-byte groups, the IPv6 alphabet exactly 16 bytes
  await codecApi('Base85Codec.z85', Base85Codec.z85, data.sublist(0, 336));
  await codecApi('Base85Codec.ipv6', Base85Codec.ipv6, data.sublist(0, 16));

  check('codec: override', toBase32(data, codec: Base32Codec.crockford),
      String.fromCharCodes(Base32Codec.crockford.encode(data)));
  check(
      'fromBase32 codec:',
      fromBase32(toBase32(data, codec: Base32Codec.z), codec: Base32Codec.z)
          .length,
      data.length);
  check(
      'toBase58 codec:',
      fromBase58(toBase58(data, codec: Base58Codec.ripple),
              codec: Base58Codec.ripple)
          .length,
      data.length);
  check('leading zeros kept', fromBase58(toBase58([0, 0, 1])).join(), '001');
  check('base64 mime wraps lines',
      toBase64(data, codec: Base64Codec.mime).contains('\r\n'), true);

  // the Base-16 converter types, and a hex String decoded without code units
  final Base16Encoder hexEncoder = Base16Codec.upper.encoder;
  final Base16Decoder hexDecoder = Base16Codec.lower.decoder;
  check('Base16Encoder.convert', String.fromCharCodes(hexEncoder.convert(data)),
      toHex(data, upper: true));
  check('Base16Decoder.decode', toHex(hexDecoder.decode(toHex(data))),
      toHex(data));
}
