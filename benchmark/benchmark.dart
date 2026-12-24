// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'package:microbench/microbench.dart';

import '_common.dart';

import 'base16.dart' as base16;
import 'base2.dart' as base2;
import 'base32.dart' as base32;
import 'base36.dart' as base36;
import 'base45.dart' as base45;
import 'base58.dart' as base58;
import 'base62.dart' as base62;
import 'base64.dart' as base64;
import 'base85.dart' as base85;
import 'base8.dart' as base8;
import 'bech32.dart' as bech32;
import 'bigint.dart' as bigint;
import 'crypt.dart' as crypt;
import 'imap_utf7.dart' as imap;
import 'latin1.dart' as latin1;
import 'nfc.dart' as nfc;
import 'pem.dart' as pem;
import 'percent.dart' as percent;
import 'punycode.dart' as punycode;
import 'quoted_printable.dart' as qp;
import 'utf16.dart' as utf16;
import 'utf32.dart' as utf32;
import 'utf8.dart' as utf8;

// ---------------------------------------------------------------------
// Suites
// ---------------------------------------------------------------------

/// The encoders, a suite per codec in the order of the README codec table,
/// with its rows for a payload of `size` bytes. convertlib comes first in
/// each, so it is the baseline of the ratios.
final encoders = <String, List<Benchmark> Function(int size)>{
  'Base-2': (size) => [base2.ConvertlibBinaryEncode(size)],
  'Base-8': (size) => [base8.ConvertlibOctalEncode(size)],
  'Base-16': (size) => [
        base16.ConvertlibHexEncode(size),
        base16.ConvertHexEncode(size),
        base16.BaseCodecsHexEncode(size),
        base16.HexPackageHexEncode(size),
      ],
  'Base-32': (size) => [
        base32.ConvertlibBase32Encode(size),
        base32.BaseCodecsBase32Encode(size),
        base32.Base32PackageEncode(size),
      ],
  'Base-36': (size) => [
        base36.ConvertlibBase36Encode(size),
        base36.BigIntBase36Encode(size),
      ],
  'Base-45': (size) => [base45.ConvertlibBase45Encode(size)],
  'Base-58': (size) => [
        base58.ConvertlibBase58Encode(size),
        base58.BaseCodecsBase58Encode(size),
      ],
  'Base-62': (size) => [
        base62.ConvertlibBase62Encode(size),
        base62.BaseXBase62Encode(size),
      ],
  'Base-64': (size) => [
        base64.ConvertlibBase64Encode(size),
        base64.ConvertBase64Encode(size),
      ],
  'Base-85': (size) => [
        base85.ConvertlibBase85Encode(size),
        base85.BaseCodecsBase85Encode(size),
      ],
  'Z85': (size) => [
        base85.ConvertlibZ85Encode(size),
        base85.BaseCodecsZ85Encode(size),
      ],
  'Bech32': (size) => [bech32.ConvertlibBech32Encode(size)],
  'Punycode': (size) => [punycode.ConvertlibPunycodeEncode(size)],
  'IMAP UTF-7': (size) => [imap.ConvertlibImapUtf7Encode(size)],
  'Percent': (size) => [
        percent.ConvertlibPercentEncode(size),
        percent.DartCorePercentEncode(size),
      ],
  'Quoted-Printable': (size) => [qp.ConvertlibQuotedPrintableEncode(size)],
  'UTF-8': (size) => [
        utf8.ConvertlibUtf8Encode(size),
        utf8.DartConvertUtf8Encode(size),
      ],
  'UTF-8 (ASCII)': (size) => [
        utf8.ConvertlibUtf8Encode(size, ascii: true),
        utf8.DartConvertUtf8Encode(size, ascii: true),
      ],
  'UTF-16': (size) => [utf16.ConvertlibUtf16Encode(size)],
  'UTF-32': (size) => [
        utf32.ConvertlibUtf32Encode(size),
        utf32.CharsetUtf32Encode(size),
      ],
  'Latin-1 / ISO-8859-1': (size) => [
        latin1.ConvertlibLatin1Encode(size),
        latin1.DartLatin1Encode(size),
      ],
  'ASCII': (size) => [
        latin1.ConvertlibAsciiEncode(size),
        latin1.DartAsciiEncode(size),
      ],
  'PEM': (size) => [
        pem.ConvertlibPemEncode(size),
        pem.ConvertPemEncode(size),
      ],
};

/// The decoders, mirroring [encoders].
final decoders = <String, List<Benchmark> Function(int size)>{
  'Base-2': (size) => [base2.ConvertlibBinaryDecode(size)],
  'Base-8': (size) => [base8.ConvertlibOctalDecode(size)],
  'Base-16': (size) => [
        base16.ConvertlibHexDecode(size),
        base16.ConvertHexDecode(size),
        base16.BaseCodecsHexDecode(size),
        base16.HexPackageHexDecode(size),
      ],
  'Base-32': (size) => [
        base32.ConvertlibBase32Decode(size),
        base32.BaseCodecsBase32Decode(size),
        base32.Base32PackageDecode(size),
      ],
  'Base-36': (size) => [
        base36.ConvertlibBase36Decode(size),
        base36.BigIntBase36Decode(size),
      ],
  'Base-45': (size) => [base45.ConvertlibBase45Decode(size)],
  'Base-58': (size) => [
        base58.ConvertlibBase58Decode(size),
        base58.BaseCodecsBase58Decode(size),
      ],
  'Base-62': (size) => [
        base62.ConvertlibBase62Decode(size),
        base62.BaseXBase62Decode(size),
      ],
  'Base-64': (size) => [
        base64.ConvertlibBase64Decode(size),
        base64.ConvertBase64Decode(size),
      ],
  'Base-85': (size) => [
        base85.ConvertlibBase85Decode(size),
        base85.BaseCodecsBase85Decode(size),
      ],
  'Z85': (size) => [
        base85.ConvertlibZ85Decode(size),
        base85.BaseCodecsZ85Decode(size),
      ],
  'Bech32': (size) => [bech32.ConvertlibBech32Decode(size)],
  'Punycode': (size) => [punycode.ConvertlibPunycodeDecode(size)],
  'IMAP UTF-7': (size) => [imap.ConvertlibImapUtf7Decode(size)],
  'Percent': (size) => [
        percent.ConvertlibPercentDecode(size),
        percent.DartCorePercentDecode(size),
      ],
  'Quoted-Printable': (size) => [qp.ConvertlibQuotedPrintableDecode(size)],
  'UTF-8': (size) => [
        utf8.ConvertlibUtf8Decode(size),
        utf8.DartConvertUtf8Decode(size),
      ],
  'UTF-8 (ASCII)': (size) => [
        utf8.ConvertlibUtf8Decode(size, ascii: true),
        utf8.DartConvertUtf8Decode(size, ascii: true),
      ],
  'UTF-8 (Latin-1)': (size) => [
        utf8.ConvertlibUtf8Decode(size, script: utf8.Script.latin1),
        utf8.DartConvertUtf8Decode(size, script: utf8.Script.latin1),
      ],
  'UTF-8 (Cyrillic)': (size) => [
        utf8.ConvertlibUtf8Decode(size, script: utf8.Script.cyrillic),
        utf8.DartConvertUtf8Decode(size, script: utf8.Script.cyrillic),
      ],
  'UTF-8 (CJK)': (size) => [
        utf8.ConvertlibUtf8Decode(size, script: utf8.Script.cjk),
        utf8.DartConvertUtf8Decode(size, script: utf8.Script.cjk),
      ],
  'UTF-16': (size) => [
        utf16.ConvertlibUtf16Decode(size),
        utf16.CharsetUtf16Decode(size),
      ],
  'UTF-32': (size) => [
        utf32.ConvertlibUtf32Decode(size),
        utf32.CharsetUtf32Decode(size),
      ],
  'Latin-1 / ISO-8859-1': (size) => [
        latin1.ConvertlibLatin1Decode(size),
        latin1.DartLatin1Decode(size),
      ],
  'ASCII': (size) => [
        latin1.ConvertlibAsciiDecode(size),
        latin1.DartAsciiDecode(size),
      ],
  'PEM': (size) => [
        pem.ConvertlibPemDecode(size),
        pem.ConvertPemDecode(size),
      ],
};

/// The BigInt conversions. BigInt arithmetic is superlinear, so these are
/// measured over smaller payloads than the codec suites.
final bigints = <String, List<Benchmark> Function(int size)>{
  'bytes → BigInt': (size) => [
        bigint.ConvertlibBigIntEncode(size),
        bigint.HexParseBigIntEncode(size),
        bigint.PointyCastleBigIntEncode(size),
      ],
  'BigInt → bytes': (size) => [
        bigint.ConvertlibBigIntDecode(size),
        bigint.HexParseBigIntDecode(size),
        bigint.PointyCastleBigIntDecode(size),
      ],
};

/// The crypt conversions for one sample of [crypt.samples]. Unlike the other
/// suites, the columns are fixed sample strings rather than payload sizes.
final crypts =
    <String, List<Benchmark> Function(MapEntry<String, String> sample)>{
  'fromCrypt': (sample) =>
      [crypt.ConvertlibCryptDecode('convertlib', sample.value)],
  'toCrypt': (sample) =>
      [crypt.ConvertlibCryptEncode('convertlib', sample.value)],
};

// ---------------------------------------------------------------------
// Main
// ---------------------------------------------------------------------

final bigintSizes = [1 << 12, 1 << 8, 1 << 5];

String _cryptHeader(MapEntry<String, String> sample) =>
    '${sample.key} (${sample.value.length} chars)';

void writeHeaders(StringSink out) {
  out.writeln("## 🚀 Benchmarks");
  out.writeln();
  out.writeln("### Libraries");
  out.writeln();
  out.writeln("- **Convertlib** : https://pub.dev/packages/convertlib");
  out.writeln("- **Base Codecs** : https://pub.dev/packages/base_codecs");
  out.writeln("- **Base32** : https://pub.dev/packages/base32");
  out.writeln("- **Base X** : https://pub.dev/packages/base_x");
  out.writeln("- **Charset** : https://pub.dev/packages/charset");
  out.writeln("- **Convert** : https://pub.dev/packages/convert");
  out.writeln("- **Hex** : https://pub.dev/packages/hex");
  out.writeln("- **PointyCastle** : https://pub.dev/packages/pointycastle");
  out.writeln("- **Unorm Dart** : https://pub.dev/packages/unorm_dart");
  out.writeln(
      "- **Dart Convert** : https://api.dart.dev/stable/dart-convert/dart-convert-library.html");
  out.writeln();
  out.writeln(
      "> UTF-8 throughput is measured per source code point, not per byte.");
  out.writeln("> Normalization throughput is measured per UTF-16 unit.");
  out.writeln(
      "> Crypt throughput is measured per character of the hash string.");
  out.writeln(
      "> Base-36, Base-58 and Base-62 are quadratic in the input size, so "
      "they are measured only up to "
      "${formatSize(base58.base58MaxSize)}; larger cells are left empty.");
  out.writeln();
}

/// Writes every table. `scripts/benchmark.sh` runs it compiled, as
/// `benchmark --format=html --out=BENCHMARK.md`; while developing, try
/// `dart run benchmark/benchmark.dart --quick --filter=Base-64`.
Future<void> main(List<String> args) => microbench(args, () async {
      writeHeaders(RunSettings.current.out!);
      await measureSizes('Encoding', encoders);
      await measureSizes('Decoding', decoders);
      await measureSizes('Normalization', nfc.suites, suiteHeader: 'Text');
      await measureSizes('BigInt', bigints, sizes: bigintSizes);
      await measureTable(
        'Crypt',
        crypt.samples.entries.toList(),
        _cryptHeader,
        crypts,
      );
    });
