import 'package:convertlib/convertlib.dart';

void main() {
  final data = toUtf8('convertlib');

  print('Bytes as text');
  print('  hex        ${toHex(data)}');
  print('  base32     ${toBase32(data, codec: Base32Codec.crockford)}');
  print('  base58     ${toBase58(data)}');
  print('  base64url  ${toBase64(data, url: true, padding: false)}');
  print('  ascii85    ${toBase85(data)}');
  print('  multibase  ${toMultibase(data, Multibase.base36)}');
  print('');

  print('Text for URLs, mail and domains');
  print('  punycode   ${toPunycode('münchen.de', domain: true)}');
  print('  percent    ${toPercent(toUtf8('a b/é?'), component: true)}');
  print('  mail head  ${toQuotedPrintable(toUtf8('Grüße'), header: true)}');
  print('  utf-16le   ${toHex(toUtf16('A€', littleEndian: true))}');
  print('');

  print('Addresses and password hashes');
  final program = fromHex('751e76e8199196d454941c45d1b3a323f1433bd6');
  print('  segwit     ${toSegwitAddress('bc', 0, program)}');
  final hash = CryptData.builder('argon2id')
      .version('19')
      .param('m', 65536)
      .param('t', 3)
      .param('p', 4)
      .saltBytes(toUtf8('saltsalt'))
      .hashBytes(List.generate(12, (i) => i))
      .build();
  print('  crypt      ${toCrypt(hash)}');
  print('');

  print('A codec picked by name at run time');
  final charset = Codecs.getByName('ISO-8859-1');
  if (charset is Charset) {
    final text = charset.decode([99, 97, 102, 233]);
    print('  ISO-8859-1 ${charset.name}: $text');
  }
  final encoding = Codecs.getByName('z85');
  if (encoding is ByteEncoding) {
    print('  z85        ${encoding.encode([0x86, 0x4F, 0xD2, 0x6F])}');
  }
  print('');

  print('Lenient decoding, safe errors');
  print('  fromHex    ${fromHex('DEADbeef')}');
  print('  tryFrom    ${tryFromBase64('not base64!')}');
  try {
    fromBase64('c2VjcmV0!');
  } on FormatException catch (e) {
    print('  error      ${e.message}');
  }
}
