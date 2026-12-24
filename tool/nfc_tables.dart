// Generates the tables of toNfc() and the vectors of its test from the Unicode
// Character Database.
//
// Download UnicodeData.txt, DerivedNormalizationProps.txt and
// NormalizationTest.txt of one version into a folder, from
// https://www.unicode.org/Public/UCD/latest/ucd/, then run:
//
//   dart run tool/nfc_tables.dart <folder>
//   dart format lib/src/codecs/nfc/nfc_tables.dart test/fixtures/nfc_vectors.dart
//
// It writes both files, and checks what the code in lib/src/codecs/nfc/nfc.dart
// relies on. For a newer version of Unicode, change the version in the
// documentation of toNfc() too.

import 'dart:io';

const _tables = 'lib/src/codecs/nfc/nfc_tables.dart';
const _vectors = 'test/fixtures/nfc_vectors.dart';

/// The characters in a block of the first table, as a power of two.
const _shift = 5;

/// Combining class by code point, without the zeros.
final classes = <int, int>{};

/// Canonical decomposition by code point, one step deep.
final steps = <int, List<int>>{};

/// NFC_Quick_Check by code point, `N` or `M`.
final quickCheck = <int, String>{};

/// The code points that never come out of a composition.
final excluded = <int>{};

/// The version in the first line of DerivedNormalizationProps.txt.
String version = '';

void main(List<String> args) {
  final folder = args.single;
  readData(folder);
  File(_tables).writeAsStringSync(tables());
  File(_vectors).writeAsStringSync(vectors(folder));
  stdout.writeln('Unicode $version: wrote $_tables and $_vectors');
}

void ensure(bool condition, String what) {
  if (!condition) throw StateError('The code relies on this: $what');
}

int hex(String text) => int.parse(text, radix: 16);

List<int> points(String text) => [
      for (final x in text.trim().split(' ')) hex(x),
    ];

void readData(String folder) {
  for (final line in File('$folder/UnicodeData.txt').readAsLinesSync()) {
    final f = line.split(';');
    if (f[3] != '0') classes[hex(f[0])] = int.parse(f[3]);
    if (f[5].isNotEmpty && !f[5].startsWith('<')) {
      steps[hex(f[0])] = points(f[5]);
    }
  }
  final props = File('$folder/DerivedNormalizationProps.txt').readAsLinesSync();
  version = RegExp(r'(\d+\.\d+\.\d+)\.txt').firstMatch(props.first)!.group(1)!;
  for (final line in props) {
    final f = line.split('#').first.split(';').map((x) => x.trim()).toList();
    if (f.length < 2) continue;
    final ends = f[0].split('..').map(hex).toList();
    for (var c = ends.first; c <= ends.last; c++) {
      if (f[1] == 'NFC_QC') quickCheck[c] = f[2];
      if (f[1] == 'Full_Composition_Exclusion') excluded.add(c);
    }
  }
}

/// The full canonical decomposition of [c].
List<int> decompose(int c) => [
      for (final x in steps[c] ?? const <int>[])
        ...steps.containsKey(x) ? decompose(x) : [x],
    ];

bool isHangulPart(int c) =>
    c >= 0x1161 && c <= 0x1175 || c >= 0x11A8 && c <= 0x11C2;

String tables() {
  // The pairs that compose, by their second character.
  final pairs = <int, List<(int, int)>>{};
  for (final MapEntry(key: c, value: d) in steps.entries) {
    if (d.length == 2 && !excluded.contains(c)) {
      pairs.putIfAbsent(d[1], () => []).add((d[0], c));
      ensure(d[0] >> 16 == c >> 16, 'a pair and its first are in one plane');
      ensure(c < 0x20000, 'only the first two planes compose');
    }
  }

  final seconds = <int>[0, 0, 0, 0]; // the first entry is for Hangul
  final combined = <int>[];
  final entry = <int, int>{};
  for (final c in pairs.keys.toList()..sort()) {
    final run = pairs[c]!..sort((a, b) => a.$1.compareTo(b.$1));
    final start = combined.length >> 1;
    for (final (first, whole) in run) {
      combined.addAll([first & 0xFFFF, whole & 0xFFFF]);
    }
    final low = run.where((x) => x.$1 < 0x10000).length;
    entry[c] = seconds.length >> 2;
    seconds.addAll([classes[c] ?? 0, start, start + low, start + run.length]);
  }
  ensure(entry.length < 0xFF, 'an entry fits below 0x200');

  // What nfcBlocks says about each character that isn't plain.
  final info = <int, int>{...classes};
  final parts = <int>[];
  for (final MapEntry(key: c, value: check) in quickCheck.entries) {
    if (steps.containsKey(c)) continue; // below
    if (check == 'N') {
      ensure(c >= 0xAC00, 'only a decomposition is never in NFC');
    } else if (isHangulPart(c)) {
      info[c] = 0x100;
    } else {
      ensure(entry.containsKey(c), 'what may attach is second in a pair');
      info[c] = 0x100 + entry[c]!;
    }
  }
  for (final c in pairs.keys) {
    ensure(quickCheck[c] == 'M', 'what is second in a pair may attach');
    ensure(!steps.containsKey(c), 'what is second in a pair is no composite');
  }
  for (final c in steps.keys.toList()..sort()) {
    final whole = decompose(c);
    final first = whole.first, plain = !quickCheck.containsKey(c);
    ensure(!plain || !classes.containsKey(c), 'a mark that decomposes goes');
    ensure(!plain || !classes.containsKey(first) && !pairs.containsKey(first),
        'nothing attaches before a character that is in NFC');
    info[c] = 0x200 + (parts.length << 1 | (plain ? 0 : 1));
    final units = String.fromCharCodes(whole).codeUnits;
    parts.addAll([units.length, ...units]);
  }

  final last = info.keys.reduce((a, b) => a > b ? a : b);
  final index = <int>[], blocks = <int>[], known = <String, int>{};
  for (var at = 0; at <= last; at += 1 << _shift) {
    final block = [for (var i = 0; i < 1 << _shift; i++) info[at + i] ?? 0];
    index.add(known.putIfAbsent(block.join(','), () {
      blocks.addAll(block);
      return (blocks.length >> _shift) - 1;
    }));
  }
  for (var c = 0; c < 0x300; c++) {
    ensure((info[c] ?? 0).isEven && (info[c] ?? 0x200) >= 0x200,
        'a character below U+0300 is in NFC and attaches to nothing');
  }
  for (var c = 0xD800; c < 0xE000; c++) {
    ensure(!info.containsKey(c), 'a surrogate is a plain character');
  }

  return '''
// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

// Generated by tool/nfc_tables.dart from Unicode $version. Do not edit.
//
// The tables are strings to save memory. As constant lists they took 156 KiB
// more in an app that calls toNfc, and most text took 1 to 8% longer.
//
// They are made from data files of the Unicode Character Database, under this
// license:
//
${license.map((x) => x.isEmpty ? '//' : '// $x').join('\n')}

/// The last character that is in [nfcIndex].
const int nfcLast = 0x${last.toRadixString(16).toUpperCase()};

/// The number of the block in [nfcBlocks] for each ${1 << _shift} characters.
const String nfcIndex =${literal(index)};

/// What each character does, in blocks of ${1 << _shift}:
///
/// - 0: nothing attaches it to the text before, and it has no parts.
/// - 1 to 0xFF: a mark with this combining class that is in no pair.
/// - 0x100 to 0x1FF: it may form a pair with what is before. The rest is its
///   entry in [nfcSeconds]. The parts of Hangul syllables have entry 0.
/// - From 0x200: it has parts, at half of the rest in [nfcParts]. If the rest is
///   odd, the character itself may not stay in NFC.
const String nfcBlocks =${literal(blocks)};

/// The number of units of a full decomposition, then the units.
const String nfcParts =${literal(parts)};

/// Four numbers for each character that is second in a pair: its combining
/// class, where its pairs start in [nfcPairs], where those with a first
/// character above U+FFFF start, and where they end.
const String nfcSeconds =${literal(seconds)};

/// Pairs by their second and then their first character: the low 16 bits of
/// the first, and of the character they form.
const String nfcPairs =${literal(combined)};
''';
}

/// [values] as string literals of at most 76 characters a line.
String literal(List<int> values) {
  ensure(String.fromCharCodes(values).runes.every((x) => x >> 11 != 0x1B),
      'a table holds no unpaired surrogate');
  final out = StringBuffer(), line = StringBuffer();
  for (final x in values) {
    final text = switch (x) {
      0x24 || 0x27 || 0x5C => '\\${String.fromCharCode(x)}',
      >= 0x20 && < 0x7F => String.fromCharCode(x),
      < 0x100 => '\\x${x.toRadixString(16).padLeft(2, '0')}',
      _ => '\\u${x.toRadixString(16).padLeft(4, '0')}',
    };
    if (line.length + text.length > 72) {
      out.write("\n    '$line'");
      line.clear();
    }
    line.write(text);
  }
  out.write("\n    '$line'");
  return '$out';
}

String vectors(String folder) {
  final out = StringBuffer('''
// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

// Generated by tool/nfc_tables.dart from NormalizationTest.txt of Unicode
// $version. Do not edit.
//
// https://www.unicode.org/Public/$version/ucd/NormalizationTest.txt, under the
// license in lib/src/codecs/nfc/nfc_tables.dart.
//
// Each line has the columns of that file, in hex: source; NFC; NFD; NFKC; NFKD.
// Columns at the end that repeat NFC, NFD, or NFC and NFD again, are left out.
// So are the lines of part 1 whose first three columns are equal, and those of
// Hangul syllables, which the test computes.

''');
  var part = '';
  final lines = <String>[];
  void flush() {
    if (part.isEmpty) return;
    out.writeln('/// ${part.substring(part.indexOf('#') + 2)}.');
    out.writeln("const nfcPart${part[5]} = '''");
    lines.forEach(out.writeln);
    out.writeln("''';\n");
    lines.clear();
  }

  final file = File('$folder/NormalizationTest.txt').readAsLinesSync();
  ensure(file.first.contains(version), 'all files are of one version');
  for (final line in file) {
    if (line.startsWith('@Part')) {
      flush();
      part = line;
    } else if (line.isNotEmpty && !line.startsWith('#')) {
      final c = line.split(';').take(5).toList();
      if (part.startsWith('@Part1')) {
        final x = hex(c[0]);
        if (c[0] == c[1] && c[1] == c[2] || x >= 0xAC00 && x <= 0xD7A3) {
          continue;
        }
      }
      if (c[3] == c[1] && c[4] == c[2]) {
        c.length = c[2] == c[1] ? 2 : 3;
      }
      lines.add(c.join(';'));
    }
  }
  flush();
  return '${'$out'.trimRight()}\n';
}

/// https://www.unicode.org/license.txt
final license = '''
UNICODE LICENSE V3

COPYRIGHT AND PERMISSION NOTICE

Copyright © 1991-2026 Unicode, Inc.

NOTICE TO USER: Carefully read the following legal agreement. BY
DOWNLOADING, INSTALLING, COPYING OR OTHERWISE USING DATA FILES, AND/OR
SOFTWARE, YOU UNEQUIVOCALLY ACCEPT, AND AGREE TO BE BOUND BY, ALL OF THE
TERMS AND CONDITIONS OF THIS AGREEMENT. IF YOU DO NOT AGREE, DO NOT
DOWNLOAD, INSTALL, COPY, DISTRIBUTE OR USE THE DATA FILES OR SOFTWARE.

Permission is hereby granted, free of charge, to any person obtaining a
copy of data files and any associated documentation (the "Data Files") or
software and any associated documentation (the "Software") to deal in the
Data Files or Software without restriction, including without limitation
the rights to use, copy, modify, merge, publish, distribute, and/or sell
copies of the Data Files or Software, and to permit persons to whom the
Data Files or Software are furnished to do so, provided that either (a)
this copyright and permission notice appear with all copies of the Data
Files or Software, or (b) this copyright and permission notice appear in
associated Documentation.

THE DATA FILES AND SOFTWARE ARE PROVIDED "AS IS", WITHOUT WARRANTY OF ANY
KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF
MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT OF
THIRD PARTY RIGHTS.

IN NO EVENT SHALL THE COPYRIGHT HOLDER OR HOLDERS INCLUDED IN THIS NOTICE
BE LIABLE FOR ANY CLAIM, OR ANY SPECIAL INDIRECT OR CONSEQUENTIAL DAMAGES,
OR ANY DAMAGES WHATSOEVER RESULTING FROM LOSS OF USE, DATA OR PROFITS,
WHETHER IN AN ACTION OF CONTRACT, NEGLIGENCE OR OTHER TORTIOUS ACTION,
ARISING OUT OF OR IN CONNECTION WITH THE USE OR PERFORMANCE OF THE DATA
FILES OR SOFTWARE.

Except as contained in this notice, the name of a copyright holder shall
not be used in advertising or otherwise to promote the sale, use or other
dealings in these Data Files or Software without prior written
authorization of the copyright holder.'''
    .split('\n');
