// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:convertlib/convertlib.dart';

import 'harness.dart';

/// The typed-data helpers, used the way a protocol or file parser does.
void typedDataApi() {
  section('Typed data');

  // Any list of bytes into a new Uint8List of its own, like
  // Uint8List.fromList.
  final plain =
      run('toUint8List(List<int>)', () => toUint8List(text.codeUnits));
  check('toUint8List(List<int>) bytes', plain?.length, text.length);
  // Read-only use: the same bytes, without a copy.
  check('asUint8List(Uint8List) is shared', identical(asUint8List(data), data),
      true);
  check('asUint8List(List<int>) bytes', asUint8List(text.codeUnits).length,
      text.length);
  // Strict bytes: a value above 255 is an error, not clipped.
  checkThrows<FormatException>('asUint8List(clip: false) rejects 256',
      () => asUint8List([1, 256], clip: false));
  final copy = toUint8List(data);
  check('toUint8List(Uint8List) is a copy',
      !identical(copy, data) && copy.join() == data.join(), true);

  // A length-prefixed frame: a 4-byte big-endian length, then the payload.
  final frame = Uint8List(4 + data.length);
  writeUint32(frame, 0, data.length, msbFirst: true);
  frame.setRange(4, frame.length, data);
  check('readUint32 frame length', readUint32(frame, 0, msbFirst: true),
      data.length);
  writeUint16(frame, 0, 0xCAFE);
  check('readUint16', readUint16(frame, 0), 0xCAFE);
  writeUint64(frame, 0, 1 << 40, msbFirst: true);
  check('readUint64', readUint64(frame, 0, msbFirst: true), 1 << 40);
  checkThrows<RangeError>(
      'readUint32 past the end', () => readUint32(frame, frame.length - 3));

  // An HOTP-style 8-byte big-endian counter (RFC 4226).
  final counter =
      run('fromNumber counter', () => fromNumber(42, 8, msbFirst: true));
  check('toNumber counter',
      counter == null ? null : toNumber(counter, msbFirst: true), 42);
  check(
      'fromNumber truncate', fromNumber(0x1234, 1, truncate: true).first, 0x34);
  checkThrows<ArgumentError>('fromNumber too large', () => fromNumber(256, 1));

  // Words for a block algorithm, in both byte orders, and back to bytes.
  final block = data.sublist(0, 64);
  for (final msb in [false, true]) {
    final words32 = toUint32List(block, msbFirst: msb);
    check('toUint32List msbFirst=$msb', words32.length, 16);
    check('fromUint32Words msbFirst=$msb',
        fromUint32Words(words32, msbFirst: msb).join(','), block.join(','));
    final words16 = toUint16List(block, msbFirst: msb);
    check('toUint16List msbFirst=$msb', words16.length, 32);
    check('fromUint16Words msbFirst=$msb',
        fromUint16Words(words16, msbFirst: msb).join(','), block.join(','));
    final words64 = toUint64List(block, msbFirst: msb);
    check('toUint64List msbFirst=$msb', words64.length, 8);
    check('fromUint64Words msbFirst=$msb',
        fromUint64Words(words64, msbFirst: msb).join(','), block.join(','));
  }

  // Read-only word access to an aligned block, without a copy.
  final view32 = asUint32List(block);
  check('asUint32List words', view32.join(','), toUint32List(block).join(','));
  // A view: a byte written to the block shows in its word.
  block[0] ^= 0xFF;
  check('asUint32List is a view', view32[0] & 0xFF, block[0]);
  block[0] ^= 0xFF;
  final view16 = asUint16List(block);
  check('asUint16List words', view16.join(','), toUint16List(block).join(','));
  final view64 = asUint64List(block);
  check('asUint64List words', view64.join(','), toUint64List(block).join(','));
}
