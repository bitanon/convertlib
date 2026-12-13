import 'package:convertlib/convertlib.dart';

import 'harness.dart';

// Every value of `Codecs`, by direction. The element types make the
// compiler check the type arguments of each value.

const _bytesToText = <Codecs<List<int>, String>>[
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

const _textToText = <Codecs<String, String>>[
  Codecs.punycode,
  Codecs.punycodeDomain,
  Codecs.imapUtf7,
];

const _textToBytes = <Codecs<String, List<int>>>[
  Codecs.utf8,
  Codecs.utf16,
  Codecs.utf16be,
  Codecs.utf16le,
  Codecs.utf32,
  Codecs.utf32be,
  Codecs.utf32le,
  Codecs.latin1,
  Codecs.ascii,
];

String _same(Iterable<int> x) => x.join(',');

void codecsApi() {
  section('Codecs by name');
  final all = {..._bytesToText, ..._textToText, ..._textToBytes};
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
    final input = c == Codecs.ascii || c == Codecs.latin1 ? text : unicode;
    final encoded = run(c.name, () => c.encode(input));
    if (encoded == null) continue;
    if (c.decode(encoded) == input && Codecs.getByName(c.name) == c) ok++;
  }
  check('every value round trips', ok, Codecs.values.length);
  check('Codecs.hex.codec', Codecs.hex.codec, Base16Codec.lower);

  // A charset from a Content-Type header names the convertlib codec.
  final charset = Codecs.getByName('UTF-16LE');
  check('getByName charset', charset, Codecs.utf16le);
  if (charset is Codecs<String, List<int>>) {
    check('charset decode', charset.decode(toUtf16(text, littleEndian: true)),
        text);
  }
  check('getByName IANA alias', Codecs.getByName('csISOLatin1'), Codecs.latin1);
  check('getByName unknown', Codecs.getByName('utf-7'), null);
  check('getByName null', Codecs.getByName(null), null);
  checkThrows<FormatException>(
      'Codecs.hex.decode invalid', () => Codecs.hex.decode('zz'));
}
