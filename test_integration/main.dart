import 'dart:convert' show ChunkedConversionSink, utf8;

import 'package:convertlib/convertlib.dart';

void main() {
  var inp = [0x3, 0xF1];
  print("input => $inp");
  print('');

  print("binary => ${toBinary(inp)}");
  print('');

  print("octal => ${toOctal(inp)}");
  print('');

  print("hexadecimal => ${toHex(inp)}");
  print("hexadecimal (uppercase) => ${toHex(inp, upper: true)}");
  print('');

  print("base32 => ${toBase32(inp)}");
  print("base32 (lowercase) => ${toBase32(inp, lower: true)}");
  print("base32 (no padding) => ${toBase32(inp, padding: false)}");
  print("base32 (hex) => ${toBase32(inp, codec: Base32Codec.hex)}");
  print("base32 (z-base-32) => ${toBase32(inp, codec: Base32Codec.z)}");
  print("base32 (geohash) => ${toBase32(inp, codec: Base32Codec.geohash)}");
  print("base32 (crockford) => ${toBase32(inp, codec: Base32Codec.crockford)}");
  print("base32 (word-safe) => ${toBase32(inp, codec: Base32Codec.wordSafe)}");
  print('');

  print("base64 => ${toBase64(inp)}");
  print("base64url => ${toBase64(inp, url: true)}");
  print("base64 (no padding) => ${toBase64(inp, padding: false)}");
  print("bcrypt => ${toBase64(inp, codec: Base64Codec.bcrypt)}");
  print("imap => ${toBase64(inp, codec: Base64Codec.imap)}");
  print("base85 => ${toBase85(inp)}");
  print("base85 (git) => ${toBase85(inp, codec: Base85Codec.git)}");
  print("base85 (z85) => ${toBase85([1, 2, 3, 4], codec: Base85Codec.z85)}");
  print(
      "base85 (ipv6) => ${toBase85(List.filled(16, 1), codec: Base85Codec.ipv6)}");
  print("fromBase85 => ${fromBase85('<~${toBase85(inp)}~>')}");
  print("tryFromBase85('v') => ${tryFromBase85('v')}");
  print("bech32 => ${toBech32('hi', inp)}");
  print("bech32m => ${toBech32('hi', inp, m: true)}");
  print("fromBech32 => ${fromBech32(toBech32('hi', inp)).bytes}");
  print("tryFromBech32('a1') => ${tryFromBech32('a1')}");
  print("segwit => ${toSegwitAddress('bc', 1, List.filled(32, 1))}");
  print("fromSegwitAddress => ${fromSegwitAddress('BC1SW50QGDZ25J').program}");
  print('');

  print("base36 => ${toBase36(inp)}");
  print("base36 (upper) => ${toBase36(inp, upper: true)}");
  print("fromBase36 => ${fromBase36(toBase36(inp).toUpperCase())}");
  print("tryFromBase36('a-b') => ${tryFromBase36('a-b')}");
  print("base45 => ${toBase45(inp)}");
  print("fromBase45 => ${fromBase45(toBase45(inp))}");
  print("tryFromBase45('GGW') => ${tryFromBase45('GGW')}");
  print("base58 => ${toBase58(inp)}");
  print("base58 (flickr) => ${toBase58(inp, codec: Base58Codec.flickr)}");
  print("base58 (ripple) => ${toBase58(inp, codec: Base58Codec.ripple)}");
  print("base58 (leading zeros) => ${toBase58([0, 0, ...inp])}");
  print("fromBase58 => ${fromBase58(toBase58(inp))}");
  print("tryFromBase58('0OIl') => ${tryFromBase58('0OIl')}");
  print("base62 => ${toBase62(inp)}");
  print("base62 (lowerFirst) => ${toBase62(inp, lowerFirst: true)}");
  print(
      "fromBase62 => ${fromBase62(toBase62(inp, lowerFirst: true), lowerFirst: true)}");
  print("tryFromBase62('a_b') => ${tryFromBase62('a_b')}");
  print('');

  print("punycode => ${toPunycode('bücher')}");
  print("punycode (domain) => ${toPunycode('münchen.de', domain: true)}");
  print("fromPunycode => ${fromPunycode('bcher-kva')}");
  print("fromPunycode (domain) => "
      "${fromPunycode('xn--mnchen-3ya.de', codec: PunycodeCodec.domain)}");
  print("tryFromPunycode('a-!') => ${tryFromPunycode('a-!')}");
  print('');

  print("imap utf-7 => ${toImapUtf7('Entwürfe & Notes')}");
  print("fromImapUtf7 => ${fromImapUtf7('Entw&APw-rfe &- Notes')}");
  print("fromImapUtf7 (lenient) => ${fromImapUtf7('&AGE-', lenient: true)}");
  print("fromImapUtf7 (codec) => "
      "${fromImapUtf7('&AGE-', codec: ImapUtf7Codec.lenient)}");
  print("tryFromImapUtf7('&AGE-') => ${tryFromImapUtf7('&AGE-')}");
  print('');

  print("multibase (base58btc) => ${toMultibase(inp, Multibase.base58Btc)}");
  print("multibase (base64url) => ${Multibase.base64Url.encode(inp)}");
  print("fromMultibase => ${fromMultibase('mAHllcyBtYW5pICE')}");
  print("Multibase.of('z7paNL19xttacUY') => "
      "${Multibase.of('z7paNL19xttacUY')?.code}");
  print("Multibase.base16.decode('f00ff') => "
      "${Multibase.base16.decode('f00ff')}");
  print("tryFromMultibase('1abc') => ${tryFromMultibase('1abc')}");
  print('');

  print("percent => ${toPercent(utf8.encode('a b/é'))}");
  print("percent (component) => ${toPercent(inp, component: true)}");
  print("percent (form) => ${toPercent(utf8.encode('a b+c'), form: true)}");
  print("percent (custom) => "
      "${toPercent(inp, codec: PercentCodec.custom('abcdef'))}");
  print("fromPercent => ${utf8.decode(fromPercent('a%20b%2F%C3%A9'))}");
  print("fromPercent (form) => ${fromPercent('a+b%2Bc', form: true)}");
  print("quoted-printable => ${toQuotedPrintable(utf8.encode('café = 1'))}");
  print("quoted-printable (binary) => "
      "${toQuotedPrintable(utf8.encode('a\r\nb'), binary: true)}");
  print("quoted-printable (header) => "
      "${toQuotedPrintable(utf8.encode('a b?'), header: true)}");
  print("quoted-printable (bytes) => ${toQuotedPrintableBytes(inp)}");
  print("fromQuotedPrintable => "
      "${utf8.decode(fromQuotedPrintable('caf=C3=A9 =3D 1'))}");
  print("fromQuotedPrintable (header) => "
      "${fromQuotedPrintable('a_b=3F', codec: QuotedPrintableCodec.header)}");
  print("tryFromQuotedPrintable('€') => "
      "${tryFromQuotedPrintable('€')}");
  print("tryFromPercent('%4') => ${tryFromPercent('%4')}");
  print("utf16 => ${toUtf16('hé')}");
  print("utf16 (LE, BOM) => ${toUtf16('hé', littleEndian: true, bom: true)}");
  print("fromUtf16 (BOM) => "
      "${fromUtf16([0xFF, 0xFE, 0x68, 0], codec: UTF16Codec.standard)}");
  print("fromUtf16 (lenient) => "
      "${fromUtf16([0xD8, 0], allowMalformed: true).codeUnits}");
  print("tryFromUtf16([0]) => ${tryFromUtf16([0])}");
  print("utf32 => ${toUtf32('hé')}");
  print("fromUtf32 => ${fromUtf32([0, 0, 0, 0x68])}");
  print("tryFromUtf32([0, 0x11, 0, 0]) => ${tryFromUtf32([0, 0x11, 0, 0])}");
  print("UTF32Codec(littleEndian) => "
      "${const UTF32Codec(littleEndian: true).encoder.convert([0x1F600])}");
  print('');

  print("base64 (bytes) => ${toBase64Bytes(inp)}");
  print("base64 (mime) => ${toBase64(inp, codec: Base64Codec.mime)}");
  print("base64 (wrapped) => "
      "${toBase64(inp, codec: Base64Codec.wrapped(4, lineSeparator: ' '))}");
  print("fromBase64 (pem) => "
      "${fromBase64(toBase64(inp, codec: Base64Codec.pem), codec: Base64Codec.pem)}");
  print("tryFromHex('zz') => ${tryFromHex('zz')}");
  print("tryFromBase64(valid) => ${tryFromBase64(toBase64(inp))}");
  print("constantTimeEquals => ${constantTimeEquals(inp, List.of(inp))}");
  print('');

  final streamed = <int>[];
  final sink = Base64Codec.standard.encoder.startChunkedConversion(
      ChunkedConversionSink<Iterable<int>>.withCallback(
          (chunks) => chunks.forEach(streamed.addAll)));
  sink.add(inp.sublist(0, 2));
  sink.add(inp.sublist(2));
  sink.close();
  print("base64 (chunked) => ${String.fromCharCodes(streamed)}");
  print('');
}
