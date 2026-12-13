import 'dart:convert' show latin1;
import 'dart:typed_data';

import 'package:convertlib/convertlib.dart';

import 'codec_api.dart';
import 'harness.dart';

// The core classes and ByteCollector stay open so applications can define
// their own alphabets and codecs. This section does that from outside the
// package, the way a user would.

/// Forward table: index -> ASCII code.
List<int> _forward(String alphabet) => alphabet.codeUnits;

/// Reverse table: ASCII code -> index, -1 elsewhere.
List<int> _reverse(String alphabet) {
  final table = List<int>.filled(128, -1);
  for (int i = 0; i < alphabet.length; i++) {
    table[alphabet.codeUnitAt(i)] = i;
  }
  return table;
}

/// A user-defined Base-32 alphabet with '*' as padding.
final class DigitsLastCodec extends IterableCodec {
  static const _alphabet = 'abcdefghijklmnopqrstuvwxyz234567';

  @override
  final AlphabetEncoder encoder =
      AlphabetEncoder(bits: 5, alphabet: _forward(_alphabet), padding: 0x2A);

  @override
  final AlphabetDecoder decoder =
      AlphabetDecoder(bits: 5, alphabet: _reverse(_alphabet), padding: 0x2A);
}

/// A user-defined radix-7 codec built on RadixEncoder/RadixDecoder.
final class Base7Codec extends IterableCodec {
  static const _alphabet = '0123456';

  @override
  final RadixEncoder encoder =
      RadixEncoder(bits: 3, alphabet: _forward(_alphabet));

  @override
  final RadixDecoder decoder =
      RadixDecoder(bits: 3, alphabet: _reverse(_alphabet), radix: 7);
}

/// A user-defined bit converter: inverts every byte.
final class InvertEncoder extends BitEncoder {
  const InvertEncoder();
  @override
  int get source => 8;
  @override
  int get target => 8;
  @override
  Uint8List convert(Iterable<int> input) =>
      Uint8List.fromList([for (final b in input) ~b & 0xFF]);
}

final class InvertDecoder extends BitDecoder {
  const InvertDecoder();
  @override
  int get source => 8;
  @override
  int get target => 8;
  @override
  Uint8List convert(Iterable<int> input) =>
      Uint8List.fromList([for (final b in input) ~b & 0xFF]);
}

final class InvertCodec extends IterableCodec {
  const InvertCodec();
  @override
  BitEncoder get encoder => const InvertEncoder();
  @override
  BitDecoder get decoder => const InvertDecoder();
}

/// A user-defined byte-to-6-bit regrouping on ByteEncoder/ByteDecoder.
final class SixBitEncoder extends ByteEncoder {
  SixBitEncoder() : super(bits: 6);

  @override
  Uint8List convert(List<int> input) =>
      Uint8List.fromList(super.convert(input));
}

final class SixBitDecoder extends ByteDecoder {
  SixBitDecoder() : super(bits: 6);

  @override
  Uint8List convert(List<int> input) =>
      Uint8List.fromList(super.convert(input));
}

/// A user type that gets every ByteCollector format for free.
final class Token extends ByteCollector {
  @override
  final Uint8List bytes;
  const Token(this.bytes);
}

Future<void> extending() async {
  section('Extending convertlib');
  await codecApi('AlphabetEncoder/Decoder', DigitsLastCodec(), data,
      chunked: true);
  check('custom padding',
      String.fromCharCodes(DigitsLastCodec().encode([1])).endsWith('*'), true);
  await codecApi('RadixEncoder/Decoder', Base7Codec(), data.sublist(1, 50));
  // decode(String): the default reads the code units (AlphabetDecoder),
  // RadixDecoder reads the text directly; both agree with convert.
  final base32 = String.fromCharCodes(DigitsLastCodec().encoder.convert(data));
  check('ByteDecoder.decode',
      DigitsLastCodec().decoder.decode(base32).join(','), data.join(','));
  final base7 =
      String.fromCharCodes(Base7Codec().encoder.convert(data.sublist(1, 50)));
  check('RadixDecoder.decode', Base7Codec().decoder.decode(base7).join(','),
      data.sublist(1, 50).join(','));
  await codecApi('BitEncoder/BitDecoder', const InvertCodec(), data);
  final six = SixBitEncoder().convert(data).toList();
  check('ByteEncoder/ByteDecoder',
      SixBitDecoder().convert(six).take(data.length).join(','), data.join(','));

  final custom = DigitsLastCodec();
  run(
      'converter fields',
      () => [
            custom.encoder.alphabet.length,
            custom.encoder.padding,
            custom.encoder.source,
            custom.encoder.target,
            custom.encoder.bits,
            custom.decoder.alphabet.length,
            custom.decoder.padding,
            custom.decoder.source,
            custom.decoder.target,
            custom.decoder.bits,
            Base7Codec().encoder.alphabet.length,
            Base7Codec().decoder.alphabet.length,
            Base7Codec().decoder.radix,
          ]);
  final BitConverter converter = Base64Codec.standard.encoder;
  run('BitConverter', () => [converter.source, converter.target]);

  // the Base-32 and Base-64 converter classes take any alphabet
  const b32 = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ234567';
  final b32enc = Base32Encoder(alphabet: _forward(b32), padding: 0x3D);
  final b32dec = Base32Decoder(alphabet: _reverse(b32), padding: 0x3D);
  check('Base32Encoder/Decoder', b32dec.convert(b32enc.convert(data)).join(','),
      data.join(','));
  const b64 =
      'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_';
  final b64enc = Base64Encoder(alphabet: _forward(b64));
  final b64dec = Base64Decoder(alphabet: _reverse(b64));
  check('Base64Encoder/Decoder', b64dec.convert(b64enc.convert(data)).join(','),
      data.join(','));

  final token = Token(Uint8List.fromList(data.sublist(0, 32)));
  final formats = <String, Object Function()>{
    'toString': () => '$token',
    'hex': () => token.hex(true),
    'binary': () => token.binary().length,
    'octal': () => token.octal().length,
    'base32': () => token.base32(upper: false, padding: false),
    'base36': () => token.base36(upper: true),
    'base45': () => token.base45(),
    'base58': () => token.base58(codec: Base58Codec.flickr),
    'base62': () => token.base62(lowerFirst: true),
    'base64': () => token.base64(urlSafe: true, padding: false),
    'base85': () => token.base85(codec: Base85Codec.z85),
    'bech32': () => token.bech32('tok', m: true),
    'multibase': () => token.multibase(Multibase.base64Url),
    'bigInt': () => token.bigInt(endian: Endian.little),
    'number': () => token.number(32, Endian.little),
    'buffer': () => token.buffer.lengthInBytes,
    'length': () => token.length,
    'latin1': () => token.to(latin1).length,
  };
  formats.forEach((name, f) => run('ByteCollector $name', f));
  final ascii = Token(Uint8List.fromList(text.codeUnits));
  check('ByteCollector ascii/utf8', [ascii.ascii(), ascii.utf8()].join('|'),
      '$text|$text');
  final u16 = Token(toUtf16(unicode));
  check('ByteCollector utf16', u16.utf16(), unicode);
  check('ByteCollector utf32', Token(toUtf32(unicode)).utf32(), unicode);
  check('ByteCollector ==', token == Token(Uint8List.fromList(token.bytes)),
      true);
  check('ByteCollector isEqual hex', token.isEqual(token.hex()), true);
  check(
      'ByteCollector isEqual list', token.isEqual(token.bytes.toList()), true);
  check('constantTimeEquals', constantTimeEquals(token.bytes, [...token.bytes]),
      true);
}
