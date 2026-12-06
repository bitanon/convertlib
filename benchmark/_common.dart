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

/// Measures one table, titled [title], with a column per payload size in
/// [sizes] and a group per entry of [groups], whose rows it builds for one
/// size. The first row of a group is the baseline of its ratios.
///
/// A benchmark that caps its payload below a column's size is skipped there,
/// leaving the cell empty rather than reporting the capped payload's speed
/// under the column's size.
///
/// Options such as `--quick`, `--filter` and `--save` come from the command
/// line through `runMain`.
Future<Comparison> measureSizes(
  String title,
  Map<String, List<Benchmark> Function(int size)> groups, {
  List<int> sizes = messageSizes,
  String groupHeader = 'Codec',
}) {
  return runComparison(
    title: title,
    groupHeader: groupHeader,
    rowHeader: 'Library',
    columns: [for (final size in sizes) '${formatSize(size)} message'],
    renderer: renderer,
    groups: {
      for (final entry in groups.entries)
        entry.key: (c) => [
              for (final b in entry.value(sizes[c]))
                b.size == sizes[c] ? b : SkippedBenchmark(b.name),
            ],
    },
  );
}
