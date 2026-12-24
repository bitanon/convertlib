import 'dart:convert' show utf8;

import 'package:convertlib/convertlib.dart';

import 'codec_api.dart';
import 'harness.dart';

Future<void> textCodecs() async {
  section('Unicode');
  final points = unicode.runes.toList();
  check('toUtf8/fromUtf8', fromUtf8(toUtf8(unicode)), unicode);
  check('tryFromUtf8', tryFromUtf8(toUtf8(unicode)), unicode);
  check('tryFromUtf8 invalid', tryFromUtf8([0xFF]), null);
  run('fromUtf8 allowMalformed',
      () => fromUtf8([0x61, 0xFF], allowMalformed: true));
  check('toUtf8 == dart:convert', toUtf8(unicode).join(),
      utf8.encode(unicode).join());
  check('fromUtf8 codec:',
      fromUtf8([0x61, 0xFF], codec: UTF8Codec.lenient).length, 2);
  await codecApi('UTF8Codec.standard', UTF8Codec.standard, points,
      chunked: true);
  await codecApi('UTF8Codec.lenient', UTF8Codec.lenient, points, chunked: true);
  check('UTF8Encoder.encode', const UTF8Encoder().encode(unicode).join(),
      toUtf8(unicode).join());
  check('UTF8Decoder.decode',
      const UTF8Decoder(allowMalformed: true).decode(toUtf8(unicode)), unicode);
  run(
      'UTF8 bit widths',
      () => [
            const UTF8Encoder().source,
            const UTF8Encoder().target,
            const UTF8Decoder().source,
            const UTF8Decoder().target,
            const UTF8Decoder(allowMalformed: true).allowMalformed
          ]);

  for (final le in [false, true]) {
    for (final bom in [false, true]) {
      final o = 'LE=$le BOM=$bom';
      check(
          'UTF-16 $o',
          fromUtf16(toUtf16(unicode, littleEndian: le, bom: bom),
              littleEndian: le, bom: bom),
          unicode);
      check(
          'UTF-32 $o',
          fromUtf32(toUtf32(unicode, littleEndian: le, bom: bom),
              littleEndian: le, bom: bom),
          unicode);
      await codecApi(
          'UTF16Codec($o)', UTF16Codec(littleEndian: le, bom: bom), points,
          chunked: true);
      await codecApi(
          'UTF32Codec($o)', UTF32Codec(littleEndian: le, bom: bom), points,
          chunked: true);
    }
  }
  final utfCodecs = <String, IterableCodec>{
    'UTF16Codec.standard': UTF16Codec.standard,
    'UTF16Codec.bigEndian': UTF16Codec.bigEndian,
    'UTF16Codec.littleEndian': UTF16Codec.littleEndian,
    'UTF32Codec.standard': UTF32Codec.standard,
    'UTF32Codec.bigEndian': UTF32Codec.bigEndian,
    'UTF32Codec.littleEndian': UTF32Codec.littleEndian,
  };
  for (final e in utfCodecs.entries) {
    await codecApi(e.key, e.value, points, chunked: true);
  }
  check('tryFromUtf16 odd length', tryFromUtf16([0]), null);
  check('tryFromUtf32 out of range', tryFromUtf32([0, 0x11, 0, 0]), null);
  run('fromUtf16 allowMalformed',
      () => fromUtf16([0xD8, 0], allowMalformed: true).codeUnits);
  run('fromUtf32 allowMalformed',
      () => fromUtf32([0, 0x11, 0, 0], allowMalformed: true).codeUnits);
  check(
      'fromUtf16 codec:',
      fromUtf16(toUtf16(unicode, littleEndian: true),
          codec: UTF16Codec.littleEndian),
      unicode);
  check(
      'tryFromUtf16/32',
      [tryFromUtf16(toUtf16(unicode)), tryFromUtf32(toUtf32(unicode))].join(),
      unicode * 2);
  const e16 = UTF16Encoder(littleEndian: true, bom: true);
  const d16 = UTF16Decoder(littleEndian: true, bom: true, allowMalformed: true);
  check('UTF16Encoder/Decoder', d16.decode(e16.encode(unicode)), unicode);
  run(
      'UTF16 fields',
      () => [
            e16.littleEndian,
            e16.bom,
            e16.source,
            e16.target,
            d16.littleEndian,
            d16.bom,
            d16.allowMalformed,
            d16.source,
            d16.target
          ]);
  const e32 = UTF32Encoder(littleEndian: true, bom: true);
  const d32 = UTF32Decoder(littleEndian: true, bom: true, allowMalformed: true);
  check('UTF32Encoder/Decoder', d32.decode(e32.encode(unicode)), unicode);
  run(
      'UTF32 fields',
      () => [
            e32.littleEndian,
            e32.bom,
            e32.source,
            e32.target,
            d32.littleEndian,
            d32.bom,
            d32.allowMalformed,
            d32.source,
            d32.target
          ]);

  section('ISO-8859-1 and ASCII');
  const latin = 'Café crème, © 2026';
  check('toLatin1/fromLatin1', fromLatin1(toLatin1(latin)), latin);
  check('toAscii/fromAscii', fromAscii(toAscii(text)), text);
  check('tryFromLatin1', tryFromLatin1([0x100]), null);
  check('tryFromAscii', tryFromAscii([0x80]), null);
  check('fromLatin1 allowMalformed',
      fromLatin1([0x41, 0x100], allowMalformed: true), 'A�');
  check('fromAscii codec:', fromAscii([0x41, 0x80], codec: ASCIICodec.lenient),
      'A�');
  check('toLatin1 codec:', toLatin1('A', codec: ISO8859Codec.lenient).join(),
      '65');
  check('toAscii codec:', toAscii('A', codec: ASCIICodec.lenient).join(), '65');
  checkThrows<FormatException>('toAscii non-ASCII', () => toAscii(latin));
  for (final e in <String, IterableCodec>{
    'ISO8859Codec.standard': ISO8859Codec.standard,
    'ISO8859Codec.lenient': ISO8859Codec.lenient,
    'ASCIICodec.standard': ASCIICodec.standard,
    'ASCIICodec.lenient': ASCIICodec.lenient,
  }.entries) {
    await codecApi(e.key, e.value,
        e.value is ASCIICodec ? text.codeUnits : latin.codeUnits,
        chunked: true);
  }
  const eLatin = ISO8859Encoder();
  const dLatin = ISO8859Decoder(allowMalformed: true);
  check('ISO8859Encoder/Decoder', dLatin.decode(eLatin.encode(latin)), latin);
  const eAscii = ASCIIEncoder();
  const dAscii = ASCIIDecoder(allowMalformed: true);
  check('ASCIIEncoder/Decoder', dAscii.decode(eAscii.encode(text)), text);
  run(
      'ISO8859/ASCII fields',
      () => [
            eLatin.source,
            eLatin.target,
            dLatin.allowMalformed,
            dLatin.source,
            dLatin.target,
            eAscii.source,
            eAscii.target,
            dAscii.allowMalformed,
            dAscii.source,
            dAscii.target,
          ]);

  section('Punycode and IMAP UTF-7');
  check('punycode', fromPunycode(toPunycode('bücher')), 'bücher');
  check(
      'punycode domain',
      fromPunycode(toPunycode('münchen.de', domain: true), domain: true),
      'münchen.de');
  check(
      'punycode codec:',
      fromPunycode(toPunycode('日本.jp', codec: PunycodeCodec.domain),
          codec: PunycodeCodec.domain),
      '日本.jp');
  check('tryFromPunycode', tryFromPunycode(toPunycode('ñ')), 'ñ');
  check('tryFromPunycode invalid', tryFromPunycode('a-!'), null);
  stringCodecApi('PunycodeCodec.standard', PunycodeCodec.standard, 'bücher');
  stringCodecApi(
      'PunycodeCodec.domain', PunycodeCodec.domain, 'münchen.example');

  const mailbox = 'Entwürfe & Notes/日本';
  check('imap utf-7', fromImapUtf7(toImapUtf7(mailbox)), mailbox);
  check(
      'imap utf-7 codec:',
      fromImapUtf7(toImapUtf7(mailbox, codec: ImapUtf7Codec.standard),
          codec: ImapUtf7Codec.lenient),
      mailbox);
  run('fromImapUtf7 lenient', () => fromImapUtf7('&AGE-', lenient: true));
  check('tryFromImapUtf7 strict', tryFromImapUtf7('&AGE-'), null);
  check('tryFromImapUtf7', tryFromImapUtf7(toImapUtf7(mailbox)), mailbox);
  stringCodecApi('ImapUtf7Codec.standard', ImapUtf7Codec.standard, mailbox);
  stringCodecApi('ImapUtf7Codec.lenient', ImapUtf7Codec.lenient, mailbox);

  section('Normalization');
  check('toNfc', toNfc('Gru\u0308\u00DFe'), 'Gr\u00FC\u00DFe');
  check('toNfc of NFC', toNfc(unicode), unicode);
  check('toNfc, then UTF-8', toUtf8(toNfc('e\u0301')).join(),
      toUtf8('\u00E9').join());

  section('Percent and quoted-printable');
  final bytes = toUtf8('a b/é?x=1&y=+~');
  functionsApi('percent',
      to: toPercent,
      from: fromPercent,
      tryFrom: tryFromPercent,
      toBytes: toPercentBytes,
      invalid: '%4',
      input: bytes);
  functionsApi('percent component',
      to: (x) => toPercent(x, component: true),
      from: fromPercent,
      tryFrom: tryFromPercent,
      toBytes: (x) => toPercentBytes(x, component: true),
      input: bytes);
  functionsApi('percent form',
      to: (x) => toPercent(x, form: true),
      from: (s) => fromPercent(s, form: true),
      tryFrom: (s) => tryFromPercent(s, form: true),
      toBytes: (x) => toPercentBytes(x, form: true),
      input: bytes);
  final custom = PercentCodec.custom('abc', spaceAsPlus: true);
  functionsApi('percent custom',
      to: (x) => toPercent(x, codec: custom),
      from: (s) => fromPercent(s, codec: custom),
      tryFrom: (s) => tryFromPercent(s, codec: custom),
      input: bytes);
  for (final e in {
    'PercentCodec.standard': PercentCodec.standard,
    'PercentCodec.component': PercentCodec.component,
    'PercentCodec.form': PercentCodec.form,
    'PercentCodec.custom': custom,
  }.entries) {
    await codecApi(e.key, e.value, data, chunked: true);
  }

  final mail = toUtf8('Grüße =\r\nline two ${'x' * 90}');
  functionsApi('quoted-printable',
      to: toQuotedPrintable,
      from: fromQuotedPrintable,
      tryFrom: tryFromQuotedPrintable,
      toBytes: toQuotedPrintableBytes,
      invalid: '€',
      input: mail);
  functionsApi('quoted-printable binary',
      to: (x) => toQuotedPrintable(x, binary: true),
      from: fromQuotedPrintable,
      tryFrom: tryFromQuotedPrintable,
      toBytes: (x) => toQuotedPrintableBytes(x, binary: true));
  functionsApi('quoted-printable header',
      to: (x) => toQuotedPrintable(x, header: true),
      from: (s) => fromQuotedPrintable(s, header: true),
      tryFrom: (s) => tryFromQuotedPrintable(s, header: true),
      toBytes: (x) => toQuotedPrintableBytes(x, header: true),
      input: toUtf8('Subject: a b?'));
  check(
      'quoted-printable codec:',
      fromQuotedPrintable(
              toQuotedPrintable(mail, codec: QuotedPrintableCodec.binary),
              codec: QuotedPrintableCodec.standard)
          .length,
      mail.length);
  final limited = QuotedPrintableCodec.withWhitespaceLimit(76);
  final chunks = Stream<Iterable<int>>.fromIterable(
      ['hello '.codeUnits, 'world'.codeUnits]);
  final decoded = await limited.decoder.bind(chunks).expand((x) => x).toList();
  check('bounded quoted-printable stream', fromUtf8(decoded), 'hello world');
  check('bounded quoted-printable rejection',
      tryFromQuotedPrintable(' ' * 77, codec: limited), null);
  for (final e in {
    'QuotedPrintableCodec.standard': (QuotedPrintableCodec.standard, mail),
    'QuotedPrintableCodec.withWhitespaceLimit': (limited, mail),
    'QuotedPrintableCodec.binary': (QuotedPrintableCodec.binary, data),
    'QuotedPrintableCodec.header': (QuotedPrintableCodec.header, mail),
  }.entries) {
    final (codec, input) = e.value;
    await codecApi(e.key, codec, input, chunked: true);
  }
}
