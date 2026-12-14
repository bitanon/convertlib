// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:math';
import 'dart:typed_data';

import 'package:microbench/microbench.dart';

/// The payload sizes of the codec tables, largest first.
const messageSizes = [1 << 20, 1 << 10, 1 << 5];

/// [size] pseudo-random bytes, the same in every run and for every library.
///
/// Random rather than one repeated byte, so that table lookups and
/// data-dependent branches are measured as they behave on real input.
Uint8List randomBytes(int size) {
  final random = Random(size);
  final bytes = Uint8List(size);
  for (var i = 0; i < size; i++) {
    bytes[i] = random.nextInt(256);
  }
  return bytes;
}

/// Measures one table, titled [title], with a column per input in [inputs],
/// headed by [label], and a suite per entry of [suites], whose rows it builds
/// for one input. The first row of a suite, convertlib, is the baseline of
/// its ratios.
///
/// Options such as `--quick`, `--filter` and `--save` come from the command
/// line through `microbench`.
Future<Comparison> measureTable<T>(
  String title,
  List<T> inputs,
  String Function(T input) label,
  Map<String, List<Benchmark> Function(T input)> suites, {
  String suiteHeader = 'Codec',
}) {
  return compareTable(
    title: title,
    suiteHeader: suiteHeader,
    rowHeader: 'Library',
    columns: [for (final input in inputs) label(input)],
    suites: {
      for (final entry in suites.entries)
        entry.key: (c) => entry.value(inputs[c]),
    },
  );
}

/// [measureTable] with a column per payload size in [sizes].
///
/// A benchmark that caps its payload below a column's size is skipped there,
/// leaving the cell empty rather than reporting the capped payload's speed
/// under the column's size.
Future<Comparison> measureSizes(
  String title,
  Map<String, List<Benchmark> Function(int size)> suites, {
  List<int> sizes = messageSizes,
  String suiteHeader = 'Codec',
}) {
  return measureTable(
    title,
    sizes,
    (size) => '${formatSize(size)} message',
    {
      for (final entry in suites.entries)
        entry.key: (int size) => [
              for (final b in entry.value(size))
                b.size == size ? b : SkippedBenchmark(b.name),
            ],
    },
    suiteHeader: suiteHeader,
  );
}
