import 'dart:convert' show jsonDecode, jsonEncode;
import 'dart:io';
import 'dart:typed_data';

import 'package:convertlib/convertlib.dart';

import 'harness.dart';

// Flows the way applications use convertlib, end to end.
Future<void> scenarios() async {
  section('Scenarios');
  jwt();
  dataUrl();
  httpForms();
  email();
  internationalNames();
  humanIds();
  crypto();
  await streams();
}

/// A JWT: base64url without padding over JSON, split on dots.
void jwt() {
  String part(Map<String, Object> json) =>
      toBase64(toUtf8(jsonEncode(json)), url: true, padding: false);
  final token = [
    part({'alg': 'HS256', 'typ': 'JWT'}),
    part({'sub': 'alice', 'name': 'Ålice 🙂', 'iat': 1700000000}),
    toBase64(data.sublist(0, 32), url: true, padding: false),
  ].join('.');
  final claims =
      jsonDecode(fromUtf8(fromBase64(token.split('.')[1], padding: false)));
  check('JWT claims', (claims as Map)['name'], 'Ålice 🙂');
  check('JWT signature', fromBase64(token.split('.')[2], padding: false).length,
      32);
}

/// A data: URL for an inline image.
void dataUrl() {
  final png = data.sublist(0, 100);
  final url = 'data:image/png;base64,${toBase64(png)}';
  final back = fromBase64(url.substring(url.indexOf(',') + 1));
  check('data: URL', constantTimeEquals(back, png), true);
}

/// Query strings and form bodies.
void httpForms() {
  final params = {'q': 'café & crème', 'path': '/a/b?c', 'emoji': '🙂'};
  final query = params.entries
      .map((e) => '${e.key}=${toPercent(toUtf8(e.value), component: true)}')
      .join('&');
  final parsed = {
    for (final kv in query.split('&'))
      kv.split('=')[0]: fromUtf8(fromPercent(kv.split('=')[1]))
  };
  check('query string', parsed['q'], params['q']);
  final form = toPercent(toUtf8('name=Jane Doe&city=São Paulo'), form: true);
  check('form body', form.contains('+'), true);
  check('form decode', fromUtf8(fromPercent(form, form: true)),
      'name=Jane Doe&city=São Paulo');
  check('Uri.decodeComponent agrees',
      Uri.decodeComponent(toPercent(toUtf8('café'), component: true)), 'café');
}

/// A MIME message: encoded-word subject, quoted-printable body, base64
/// attachment wrapped at 76 columns.
void email() {
  const subject = 'Grüße aus München';
  final word =
      '=?UTF-8?Q?${toQuotedPrintable(toUtf8(subject), header: true)}?=';
  final inner = word.substring(10, word.length - 2);
  check('MIME subject', fromUtf8(fromQuotedPrintable(inner, header: true)),
      subject);
  final body = 'Line one = ${'ä' * 60}\r\nLine two';
  final qp = toQuotedPrintable(toUtf8(body));
  check('QP lines fit', qp.split('\r\n').every((l) => l.length <= 76), true);
  check('QP body', fromUtf8(fromQuotedPrintable(qp)), body);
  final attachment = toBase64(data, codec: Base64Codec.mime);
  check('MIME base64 lines fit',
      attachment.split('\r\n').every((l) => l.length <= 76), true);
  check('MIME attachment',
      fromBase64(attachment, codec: Base64Codec.mime).length, data.length);
}

/// IDN domains for DNS, and IMAP mailbox names.
void internationalNames() {
  const address = 'jürgen@bücher.example';
  final at = address.indexOf('@');
  final ascii =
      '${address.substring(0, at + 1)}${toPunycode(address.substring(at + 1), domain: true)}';
  check('IDN email', ascii, 'jürgen@xn--bcher-kva.example');
  check('IDN back', fromPunycode(ascii.substring(at + 1), domain: true),
      'bücher.example');
  final folders = ['INBOX', 'Entwürfe', 'Gesendete Objekte', '日本語'];
  final wire = folders.map(toImapUtf7).toList();
  check('IMAP LIST', wire.map(fromImapUtf7).join('|'), folders.join('|'));
}

/// IDs shown to people: base58 (no 0/O/I/l), base62 slugs, crockford base32
/// typed by hand, a base45 QR payload.
void humanIds() {
  final id = toBase58(data.sublist(1, 17));
  check('base58 has no ambiguous chars', RegExp('[0OIl]').hasMatch(id), false);
  final slug = toBase62(data.sublist(1, 13));
  check('base62 slug is URL-safe', RegExp(r'^[0-9A-Za-z]+$').hasMatch(slug),
      true);
  final typed = toBase32(data.sublist(0, 10), codec: Base32Codec.crockford);
  check('crockford accepts lower case',
      fromBase32(typed.toLowerCase(), codec: Base32Codec.crockford).length, 10);
  final qr = toBase45(toUtf8('HC1:{"v":[{"dn":1}]}'));
  check('base45 QR alphabet', RegExp(r'^[0-9A-Z $%*+\-./:]+$').hasMatch(qr),
      true);
  check(
      'TOTP secret', toBase32(data.sublist(0, 20), padding: false).length, 32);
}

/// Wallet addresses, content IDs, PHC strings and big numbers.
void crypto() {
  final witness = data.sublist(0, 20);
  final address = toSegwitAddress('bc', 0, witness);
  check('segwit address', address.startsWith('bc1q'), true);
  check('segwit back',
      constantTimeEquals(fromSegwitAddress(address).program, witness), true);
  final invoice = Bech32Codec.lightning
      .encode(Bech32Data.fromBytes('lnbc', data.sublist(0, 200)));
  check('lightning invoice > 90 chars', invoice.length > 90, true);
  final cid = toMultibase(data.sublist(0, 34), Multibase.base32);
  check('CID multibase prefix', Multibase.of(cid), Multibase.base32);
  check('CID back', fromMultibase(cid).length, 34);
  final phc = CryptData.builder('pbkdf2-sha256')
      .param('i', 600000)
      .saltBytes(data.sublist(0, 16))
      .hashBytes(data.sublist(16, 48))
      .build();
  final stored = toCrypt(phc);
  check('PHC iterations', fromCrypt(stored).getIntParam('i'), 600000);
  final modulus = BigInt.parse('9' * 77);
  check('BigInt over the wire', toBigInt(fromBigInt(modulus)), modulus);
}

/// Streams, as in the README: files and sockets, chunk by chunk.
Future<void> streams() async {
  final dir = Directory.systemTemp.createTempSync('convertlib_it_');
  try {
    final payload = Uint8List(200000);
    for (int i = 0; i < payload.length; i++) {
      payload[i] = (i * 31 + 7) & 0xFF;
    }
    final source = File('${dir.path}/photo.jpg')..writeAsBytesSync(payload);
    final out = File('${dir.path}/photo.b64').openWrite();
    await out.addStream(
        Base64Codec.standard.encoder.bind(source.openRead()).cast<List<int>>());
    await out.close();
    final encoded = File('${dir.path}/photo.b64').readAsStringSync();
    check('file -> base64 stream', encoded, toBase64(payload));

    final decoded = await Base64Codec.standard.decoder
        .bind(File('${dir.path}/photo.b64').openRead())
        .expand((x) => x)
        .toList();
    check('base64 stream -> bytes', decoded.length, payload.length);

    final text = await UTF8Codec.standard.decoder
        .bind(Stream.fromIterable([
          [0x68, 0xE2, 0x82],
          [0xAC]
        ]))
        .map(String.fromCharCodes)
        .join();
    check('UTF-8 split across chunks', text, 'h€');

    final hex = await Base16Codec.lower.encoder
        .bind(Stream.fromIterable([data.sublist(0, 100), data.sublist(100)]))
        .map(String.fromCharCodes)
        .join();
    check('hex stream', hex, toHex(data));
    await runAsync('radix codecs refuse chunks', () async {
      try {
        await Base58Codec.standard.encoder.bind(Stream.value(data)).toList();
        return 'no error';
      } on UnsupportedError {
        return 'UnsupportedError';
      }
    });
  } finally {
    dir.deleteSync(recursive: true);
  }
}
