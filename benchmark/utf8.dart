// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:convert' as cvt;
import 'dart:typed_data';

import 'package:convertlib/convertlib.dart';

import 'package:microbench/microbench.dart';

import '_common.dart';

/// Deterministic text mixing 1, 2, 3, and 4-byte UTF-8 sequences.
String makeText(int length) {
  var codes = List<int>.generate(length, (i) {
    switch (i & 3) {
      case 0:
        return 0x41 + (i % 26); // 1-byte: A-Z
      case 1:
        return 0x100 + (i % 0x600); // 2-byte: Latin extended and beyond
      case 2:
        return 0x4E00 + (i % 0x1000); // 3-byte: CJK
      default:
        return 0x1F300 + (i % 0x100); // 4-byte: emoji
    }
  });
  return String.fromCharCodes(codes);
}

/// Deterministic ASCII-only text (`A`-`Z`), the common case for UTF-8.
String makeAsciiText(int length) {
  return String.fromCharCodes(
    List<int>.generate(length, (i) => 0x41 + (i % 26)),
  );
}

String _text(int size, bool ascii) =>
    ascii ? makeAsciiText(size) : makeText(size);

class ConvertlibUtf8Encode extends SyncBenchmark {
  final String text;

  ConvertlibUtf8Encode(int size, {bool ascii = false})
      : text = _text(size, ascii),
        super('convertlib', size);

  @override
  Object? run() {
    return toUtf8(text);
  }
}

class ConvertlibUtf8ByteEncode extends SyncBenchmark {
  final List<int> text;

  ConvertlibUtf8ByteEncode(int size, {bool ascii = false})
      : text = _text(size, ascii).codeUnits,
        super('convertlib[convert]', size);

  @override
  Object? run() {
    return UTF8Codec.standard.encode(text);
  }
}

class DartConvertUtf8Encode extends SyncBenchmark {
  final String text;

  DartConvertUtf8Encode(int size, {bool ascii = false})
      : text = _text(size, ascii),
        super('dart:convert', size);

  @override
  Object? run() {
    return cvt.utf8.encode(text);
  }
}

class ConvertlibUtf8Decode extends SyncBenchmark {
  final Uint8List encoded;

  ConvertlibUtf8Decode(int size, {bool ascii = false})
      : encoded = cvt.utf8.encode(_text(size, ascii)),
        super('convertlib', size);

  @override
  Object? run() {
    return fromUtf8(encoded);
  }
}

class ConvertlibUtf8ByteDecode extends SyncBenchmark {
  final Uint8List encoded;

  ConvertlibUtf8ByteDecode(int size, {bool ascii = false})
      : encoded = cvt.utf8.encode(_text(size, ascii)),
        super('convertlib[convert]', size);

  @override
  Object? run() {
    return UTF8Codec.standard.decode(encoded);
  }
}

class DartConvertUtf8Decode extends SyncBenchmark {
  final Uint8List encoded;

  DartConvertUtf8Decode(int size, {bool ascii = false})
      : encoded = cvt.utf8.encode(_text(size, ascii)),
        super('dart:convert', size);

  @override
  Object? run() {
    return cvt.utf8.decode(encoded);
  }
}

void main(List<String> args) => runMain(args, () async {
      // Size counts source code points; throughput is per code point.
      await measureSizes(
          'UTF-8',
          {
            'encode': (size) => [
                  ConvertlibUtf8Encode(size),
                  ConvertlibUtf8ByteEncode(size),
                  DartConvertUtf8Encode(size),
                ],
            'encode, ASCII only': (size) => [
                  ConvertlibUtf8Encode(size, ascii: true),
                  ConvertlibUtf8ByteEncode(size),
                  DartConvertUtf8Encode(size, ascii: true),
                ],
            'decode': (size) => [
                  ConvertlibUtf8Decode(size),
                  ConvertlibUtf8ByteDecode(size),
                  DartConvertUtf8Decode(size),
                ],
            'decode, ASCII only': (size) => [
                  ConvertlibUtf8Decode(size, ascii: true),
                  ConvertlibUtf8ByteDecode(size),
                  DartConvertUtf8Decode(size, ascii: true),
                ],
          },
          groupHeader: 'Operation');
    });
