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

/// The renderer that `--format` or `--out` asks for, else plain text for the
/// terminal.
TableRenderer get renderer =>
    BenchmarkSettings.current.renderer ?? const TextTableRenderer();

/// Measures one table, titled [title], with a column per input in [inputs],
/// headed by [label], and a group per entry of [groups], whose rows it builds
/// for one input. The first row of a group, convertlib, is the baseline of
/// its ratios.
///
/// Options such as `--quick`, `--filter` and `--save` come from the command
/// line through `runMain`.
Future<Comparison> measureTable<T>(
  String title,
  List<T> inputs,
  String Function(T input) label,
  Map<String, List<Benchmark> Function(T input)> groups, {
  String groupHeader = 'Codec',
}) {
  return runComparison(
    title: title,
    groupHeader: groupHeader,
    rowHeader: 'Library',
    renderer: renderer,
    columns: [for (final input in inputs) label(input)],
    groups: {
      for (final entry in groups.entries)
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
  Map<String, List<Benchmark> Function(int size)> groups, {
  List<int> sizes = messageSizes,
  String groupHeader = 'Codec',
}) {
  return measureTable(
    title,
    sizes,
    (size) => '${formatSize(size)} message',
    {
      for (final entry in groups.entries)
        entry.key: (int size) => [
              for (final b in entry.value(size))
                b.size == size ? b : SkippedBenchmark(b.name),
            ],
    },
    groupHeader: groupHeader,
  );
}
