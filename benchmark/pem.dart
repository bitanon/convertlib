// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:convert' as cvt;
import 'dart:typed_data';

import 'package:convertlib/convertlib.dart';

import 'package:microbench/microbench.dart';

import '_common.dart';

const _label = 'CERTIFICATE';

class ConvertlibPemEncode extends SyncBenchmark {
  final PemData input;

  ConvertlibPemEncode(int size)
      : input = PemData(_label, randomBytes(size)),
        super('convertlib', size);

  @override
  Object? run() {
    return toPem(input);
  }
}

/// The straightforward alternative to `toPem`: Base-64 from `dart:convert`,
/// cut into lines of 64 characters between the two boundary lines.
class ConvertPemEncode extends SyncBenchmark {
  final Uint8List input;

  ConvertPemEncode(int size)
      : input = randomBytes(size),
        super('dart:convert', size);

  @override
  Object? run() {
    final body = cvt.base64.encode(input);
    final out = StringBuffer('-----BEGIN $_label-----\n');
    for (int i = 0; i < body.length; i += 64) {
      final end = i + 64 < body.length ? i + 64 : body.length;
      out
        ..write(body.substring(i, end))
        ..write('\n');
    }
    out.write('-----END $_label-----\n');
    return out.toString();
  }
}

class ConvertlibPemDecode extends SyncBenchmark {
  final String input;

  ConvertlibPemDecode(int size)
      : input = toPem(PemData(_label, randomBytes(size))),
        super('convertlib', size);

  @override
  Object? run() {
    return fromPem(input);
  }
}

/// The straightforward alternative to `fromPem`: drop the two boundary
/// lines, join the rest and decode it with `dart:convert`. It checks less:
/// neither the labels nor what follows the block.
class ConvertPemDecode extends SyncBenchmark {
  final String input;

  ConvertPemDecode(int size)
      : input = toPem(PemData(_label, randomBytes(size))),
        super('dart:convert', size);

  @override
  Object? run() {
    final lines = input.trimRight().split('\n');
    return cvt.base64.decode(lines.sublist(1, lines.length - 1).join());
  }
}

Future<void> main(List<String> args) => microbench(args, () async {
      await measureSizes('Encoding', {
        'PEM': (size) => [ConvertlibPemEncode(size), ConvertPemEncode(size)],
      });
      await measureSizes('Decoding', {
        'PEM': (size) => [ConvertlibPemDecode(size), ConvertPemDecode(size)],
      });
    });
