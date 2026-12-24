import 'package:convertlib/convertlib.dart';

import 'harness.dart';

// Every value of `Codecs`, by direction. The element types make the
// compiler check the type arguments of each value.

const _bytesToText = <ByteEncoding>[
  Codecs.binary,
  Codecs.octal,
  Codecs.hex,
  Codecs.hexUpper,
  Codecs.base32,
  Codecs.base32NoPadding,
  Codecs.base32Lower,
  Codecs.base32LowerNoPadding,
  Codecs.base32Hex,
  Codecs.base32HexLower,
  Codecs.base32Crockford,
  Codecs.base32Geohash,
  Codecs.base32Z,
  Codecs.base32WordSafe,
  Codecs.base36,
  Codecs.base36Upper,
  Codecs.base45,
  Codecs.base58,
  Codecs.base58Flickr,
  Codecs.base58Ripple,
  Codecs.base62,
  Codecs.base62LowerFirst,
  Codecs.base64,
  Codecs.base64NoPadding,
  Codecs.base64UrlSafe,
  Codecs.base64UrlSafeNoPadding,
  Codecs.base64Mime,
  Codecs.base64Pem,
  Codecs.base64Imap,
  Codecs.base64Bcrypt,
  Codecs.base85,
  Codecs.base85Git,
  Codecs.base85Ipv6,
  Codecs.z85,
  Codecs.percent,
  Codecs.percentComponent,
  Codecs.percentForm,
  Codecs.quotedPrintable,
  Codecs.quotedPrintableBinary,
  Codecs.quotedPrintableHeader,
];

const _textToText = <Transcoder>[
  Codecs.punycode,
  Codecs.punycodeDomain,
  Codecs.imapUtf7,
  Codecs.imapUtf7Lenient,
];

const _textToBytes = <Charset>[
  Codecs.utf8,
  Codecs.utf8Lenient,
  Codecs.utf16,
  Codecs.utf16Lenient,
  Codecs.utf16be,
  Codecs.utf16beLenient,
  Codecs.utf16le,
  Codecs.utf16leLenient,
  Codecs.utf32,
  Codecs.utf32Lenient,
  Codecs.utf32be,
  Codecs.utf32beLenient,
  Codecs.utf32le,
  Codecs.utf32leLenient,
  Codecs.latin1,
  Codecs.latin1Lenient,
  Codecs.ascii,
  Codecs.asciiLenient,
];

const _bytesToNumber = <Codecs<List<int>, BigInt>>[
  Codecs.bigInt,
  Codecs.bigIntMsbFirst,
];

const _bech32 = <Codecs<Bech32Data, String>>[
  Codecs.bech32,
  Codecs.bech32m,
  Codecs.bech32Lightning,
];

String _same(Iterable<int> x) => x.join(',');

void codecsApi() {
  section('Codecs by name');
  final all = <Codecs<Object?, Object?>>{
    ..._bytesToText,
    ..._textToText,
    ..._textToBytes,
    ..._bytesToNumber,
    ..._bech32,
    Codecs.segwit,
    Codecs.crypt,
    Codecs.pem,
  };
  check('every value listed', all.length, Codecs.values.length);

  var ok = 0;
  for (final c in _bytesToText) {
    final input = c == Codecs.base85Ipv6
        ? data.sublist(0, 16)
        : (c == Codecs.z85 ? data.sublist(0, data.length & ~3) : data);
    final encoded = run(c.name, () => c.encode(input));
    if (encoded == null) continue;
    final good = _same(c.decode(encoded)) == _same(input) &&
        Codecs.getByName(c.name) == c;
    if (good) ok++;
  }
  for (final c in _textToText) {
    final input = c == Codecs.punycodeDomain ? 'münchen.de' : unicode;
    final encoded = run(c.name, () => c.encode(input));
    if (encoded == null) continue;
    if (c.decode(encoded) == input && Codecs.getByName(c.name) == c) ok++;
  }
  for (final c in _textToBytes) {
    final narrow = c.codec is ASCIICodec || c.codec is ISO8859Codec;
    final input = narrow ? text : unicode;
    final encoded = run(c.name, () => c.encode(input));
    if (encoded == null) continue;
    if (c.decode(encoded) == input && Codecs.getByName(c.name) == c) ok++;
  }
  for (final c in _bytesToNumber) {
    const input = [0x03, 0xF1];
    final number = run(c.name, () => c.encode(input));
    if (number == null) continue;
    final good = _same(c.decode(number)) == _same(input) &&
        Codecs.getByName(c.name) == c;
    if (good) ok++;
  }
  for (final c in _bech32) {
    final input = Bech32Data.fromBytes('hi', data.sublist(0, 20));
    final encoded = run(c.name, () => c.encode(input));
    if (encoded == null) continue;
    final back = c.decode(encoded);
    final good = back.hrp == input.hrp &&
        _same(back.words) == _same(input.words) &&
        Codecs.getByName(c.name) == c;
    if (good) ok++;
  }
  final address = SegwitAddress('bc', 0, data.sublist(0, 20));
  final segwit = run('segwit', () => Codecs.segwit.encode(address));
  if (segwit != null) {
    final back = Codecs.segwit.decode(segwit);
    if (back.version == 0 && _same(back.program) == _same(address.program)) {
      ok++;
    }
  }
  const hash = CryptData('sha256', salt: 'abc');
  final crypt = run('crypt', () => Codecs.crypt.encode(hash));
  if (crypt != null && Codecs.crypt.decode(crypt) == hash) ok++;
  final block = PemData('DATA', data);
  final pem = run('pem', () => Codecs.pem.encode(block));
  if (pem != null) {
    final back = Codecs.pem.decode(pem);
    if (back.label == block.label && _same(back.bytes) == _same(data)) ok++;
  }
  check('every value round trips', ok, Codecs.values.length);
  check('Codecs.hex.codec', Codecs.hex.codec, Base16Codec.lower);
  check(
      'utf8Lenient decode', Codecs.utf8Lenient.decode([0x68, 0xFF]), 'h\uFFFD');
  check(
      'bigInt encode', Codecs.bigInt.encode([0x03, 0xF1]), BigInt.from(0xF103));

  // A charset from a Content-Type header names the convertlib codec.
  final charset = Codecs.getByName('UTF-16LE');
  check('getByName charset', charset, Codecs.utf16le);
  if (charset is Charset) {
    check('charset decode', charset.decode(toUtf16(text, littleEndian: true)),
        text);
  }
  check('Charset values', Codecs.values.whereType<Charset>().length,
      _textToBytes.length);
  check('ByteEncoding values', Codecs.values.whereType<ByteEncoding>().length,
      _bytesToText.length);
  check('Transcoder values', Codecs.values.whereType<Transcoder>().length,
      _textToText.length);
  check('getByName IANA alias', Codecs.getByName('csISOLatin1'), Codecs.latin1);
  check('getByName unknown', Codecs.getByName('utf-7'), null);
  check('getByName null', Codecs.getByName(null), null);
  checkThrows<FormatException>(
      'Codecs.hex.decode invalid', () => Codecs.hex.decode('zz'));
}
