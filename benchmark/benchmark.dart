// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'package:microbench/microbench.dart';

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
import 'percent.dart' as percent;
import 'punycode.dart' as punycode;
import 'quoted_printable.dart' as qp;
import 'utf16.dart' as utf16;
import 'utf32.dart' as utf32;
import 'utf8.dart' as utf8;

// ---------------------------------------------------------------------
// Groups
// ---------------------------------------------------------------------

/// One group of rows in a table: its label and its benchmarks for one
/// column's input, which is a payload size except in the Crypt table.
class Group<T> {
  /// Creates a group labeled [name] whose rows are built by [build].
  const Group(this.name, this.build);

  /// The group label, such as a codec name.
  final String name;

  /// The rows for one input, in the order they appear in the table.
  final List<Benchmark> Function(T input) build;
}

/// A codec of the Encoding and Decoding tables: its name, and its benchmarks
/// for one direction over a payload of `size` bytes. convertlib comes first
/// in both, so it is the baseline for the ratios.
class Codec {
  /// Creates a codec group.
  const Codec(this.name, this.encode, this.decode);

  /// The group label, the codec name of the README table.
  final String name;

  /// The encoders, one per library.
  final List<Benchmark> Function(int size) encode;

  /// The decoders, mirroring [encode].
  final List<Benchmark> Function(int size) decode;
}

/// The codecs, in the order of the README codec table.
final codecs = <Codec>[
  Codec(
    'Base-2',
    (size) => [base2.ConvertlibBinaryEncode(size)],
    (size) => [base2.ConvertlibBinaryDecode(size)],
  ),
  Codec(
    'Base-8',
    (size) => [base8.ConvertlibOctalEncode(size)],
    (size) => [base8.ConvertlibOctalDecode(size)],
  ),
  Codec(
    'Base-16',
    (size) => [
      base16.ConvertlibHexEncode(size),
      base16.BaseCodecsHexEncode(size),
      base16.ConvertHexEncode(size),
      base16.HexPackageHexEncode(size),
    ],
    (size) => [
      base16.ConvertlibHexDecode(size),
      base16.BaseCodecsHexDecode(size),
      base16.ConvertHexDecode(size),
      base16.HexPackageHexDecode(size),
    ],
  ),
  Codec(
    'Base-32',
    (size) => [
      base32.ConvertlibBase32Encode(size),
      base32.BaseCodecsBase32Encode(size),
      base32.Base32PackageEncode(size),
    ],
    (size) => [
      base32.ConvertlibBase32Decode(size),
      base32.BaseCodecsBase32Decode(size),
      base32.Base32PackageDecode(size),
    ],
  ),
  Codec(
    'Base-36',
    (size) => [
      base36.ConvertlibBase36Encode(size),
      base36.BigIntBase36Encode(size),
    ],
    (size) => [
      base36.ConvertlibBase36Decode(size),
      base36.BigIntBase36Decode(size),
    ],
  ),
  Codec(
    'Base-45',
    (size) => [base45.ConvertlibBase45Encode(size)],
    (size) => [base45.ConvertlibBase45Decode(size)],
  ),
  Codec(
    'Base-58',
    (size) => [
      base58.ConvertlibBase58Encode(size),
      base58.BaseCodecsBase58Encode(size),
    ],
    (size) => [
      base58.ConvertlibBase58Decode(size),
      base58.BaseCodecsBase58Decode(size),
    ],
  ),
  Codec(
    'Base-62',
    (size) => [
      base62.ConvertlibBase62Encode(size),
      base62.BaseXBase62Encode(size),
    ],
    (size) => [
      base62.ConvertlibBase62Decode(size),
      base62.BaseXBase62Decode(size),
    ],
  ),
  Codec(
    'Base-64',
    (size) => [
      base64.ConvertlibBase64Encode(size),
      base64.ConvertBase64Encode(size),
    ],
    (size) => [
      base64.ConvertlibBase64Decode(size),
      base64.ConvertBase64Decode(size),
    ],
  ),
  Codec(
    'Base-85',
    (size) => [
      base85.ConvertlibBase85Encode(size),
      base85.BaseCodecsBase85Encode(size),
    ],
    (size) => [
      base85.ConvertlibBase85Decode(size),
      base85.BaseCodecsBase85Decode(size),
    ],
  ),
  Codec(
    'Z85',
    (size) => [
      base85.ConvertlibZ85Encode(size),
      base85.BaseCodecsZ85Encode(size),
    ],
    (size) => [
      base85.ConvertlibZ85Decode(size),
      base85.BaseCodecsZ85Decode(size),
    ],
  ),
  Codec(
    'Bech32',
    (size) => [bech32.ConvertlibBech32Encode(size)],
    (size) => [bech32.ConvertlibBech32Decode(size)],
  ),
  Codec(
    'Punycode',
    (size) => [punycode.ConvertlibPunycodeEncode(size)],
    (size) => [punycode.ConvertlibPunycodeDecode(size)],
  ),
  Codec(
    'IMAP UTF-7',
    (size) => [imap.ConvertlibImapUtf7Encode(size)],
    (size) => [imap.ConvertlibImapUtf7Decode(size)],
  ),
  Codec(
    'Percent',
    (size) => [
      percent.ConvertlibPercentEncode(size),
      percent.DartCorePercentEncode(size),
    ],
    (size) => [
      percent.ConvertlibPercentDecode(size),
      percent.DartCorePercentDecode(size),
    ],
  ),
  Codec(
    'Quoted-Printable',
    (size) => [qp.ConvertlibQuotedPrintableEncode(size)],
    (size) => [qp.ConvertlibQuotedPrintableDecode(size)],
  ),
  Codec(
    'UTF-8',
    (size) => [
      utf8.ConvertlibUtf8Encode(size),
      utf8.DartConvertUtf8Encode(size),
    ],
    (size) => [
      utf8.ConvertlibUtf8Decode(size),
      utf8.DartConvertUtf8Decode(size),
    ],
  ),
  Codec(
    'UTF-8 (ASCII)',
    (size) => [
      utf8.ConvertlibUtf8Encode(size, ascii: true),
      utf8.DartConvertUtf8Encode(size, ascii: true),
    ],
    (size) => [
      utf8.ConvertlibUtf8Decode(size, ascii: true),
      utf8.DartConvertUtf8Decode(size, ascii: true),
    ],
  ),
  Codec(
    'UTF-16',
    (size) => [utf16.ConvertlibUtf16Encode(size)],
    (size) => [utf16.ConvertlibUtf16Decode(size)],
  ),
  Codec(
    'UTF-32',
    (size) => [utf32.ConvertlibUtf32Encode(size)],
    (size) => [utf32.ConvertlibUtf32Decode(size)],
  ),
];

/// The BigInt conversions. BigInt arithmetic is superlinear, so these are
/// measured over smaller payloads than the codec groups.
final bigints = <Group<int>>[
  Group(
    'bytes → BigInt',
    (size) => [
      bigint.ConvertlibBigIntEncode(size),
      bigint.HexParseBigIntEncode(size),
      bigint.PointyCastleBigIntEncode(size),
    ],
  ),
  Group(
    'BigInt → bytes',
    (size) => [
      bigint.ConvertlibBigIntDecode(size),
      bigint.HexParseBigIntDecode(size),
      bigint.PointyCastleBigIntDecode(size),
    ],
  ),
];

/// The crypt conversions for one sample of [crypt.samples]. Unlike the other
/// groups, the columns are fixed sample strings rather than payload sizes.
final crypts = <Group<MapEntry<String, String>>>[
  Group(
    'fromCrypt',
    (sample) => [crypt.ConvertlibCryptDecode('convertlib', sample.value)],
  ),
  Group(
    'toCrypt',
    (sample) => [crypt.ConvertlibCryptEncode('convertlib', sample.value)],
  ),
];

// ---------------------------------------------------------------------
// Main
// ---------------------------------------------------------------------

final messageSizes = [1 << 20, 1 << 10, 1 << 5];
final bigintSizes = [1 << 12, 1 << 8, 1 << 5];

String _sizeHeader(int size) => '${formatSize(size)} message';

String _cryptHeader(MapEntry<String, String> sample) =>
    '${sample.key} (${sample.value.length} chars)';

/// Measures one table of [groups], one column per input in [inputs].
///
/// Arguments left out come from [BenchmarkSettings.current], which also
/// filters rows and receives the finished table.
Future<void> measureTable<T>(
  String title,
  List<T> inputs,
  String Function(T input) label,
  List<Group<T>> groups,
) {
  return runComparison(
    title: title,
    groupHeader: 'Codec',
    rowHeader: 'Library',
    columns: [for (final input in inputs) label(input)],
    groups: {
      for (final group in groups) group.name: (c) => group.build(inputs[c]),
    },
  );
}

/// Measures a table of [groups] over payloads of [sizes] bytes.
///
/// A benchmark that caps its payload below a column's size is skipped there,
/// leaving the cell empty rather than reporting the capped payload's speed
/// under the column's size.
Future<void> measureSizes(
  String title,
  List<int> sizes,
  List<Group<int>> groups,
) {
  return measureTable<int>(title, sizes, _sizeHeader, [
    for (final group in groups)
      Group(
          group.name,
          (size) => [
                for (final b in group.build(size))
                  b.size == size ? b : SkippedBenchmark(b.name),
              ]),
  ]);
}

/// The encoders of every [codecs] entry, as groups.
List<Group<int>> get encodeGroups => [
      for (final codec in codecs) Group(codec.name, codec.encode),
    ];

/// The decoders of every [codecs] entry, as groups.
List<Group<int>> get decodeGroups => [
      for (final codec in codecs) Group(codec.name, codec.decode),
    ];

void writeHeaders(StringSink out) {
  out.writeln("## 🚀 Benchmarks");
  out.writeln();
  out.writeln("### Libraries");
  out.writeln();
  out.writeln("- **Convertlib** : https://pub.dev/packages/convertlib");
  out.writeln("- **Base Codecs** : https://pub.dev/packages/base_codecs");
  out.writeln("- **Base32** : https://pub.dev/packages/base32");
  out.writeln("- **Base X** : https://pub.dev/packages/base_x");
  out.writeln("- **Convert** : https://pub.dev/packages/convert");
  out.writeln("- **Hex** : https://pub.dev/packages/hex");
  out.writeln("- **PointyCastle** : https://pub.dev/packages/pointycastle");
  out.writeln(
      "- **Dart Convert** : https://api.dart.dev/stable/dart-convert/dart-convert-library.html");
  out.writeln();
  out.writeln(
      "> UTF-8 throughput is measured per source code point, not per byte.");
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
Future<void> main(List<String> args) => runMain(args, () async {
      writeHeaders(BenchmarkSettings.current.out!);
      await measureSizes('Encoding', messageSizes, encodeGroups);
      await measureSizes('Decoding', messageSizes, decodeGroups);
      await measureSizes('BigInt', bigintSizes, bigints);
      await measureTable<MapEntry<String, String>>(
        'Crypt',
        crypt.samples.entries.toList(),
        _cryptHeader,
        crypts,
      );
    });
