// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'codec.dart';

/// The sink of a chunked conversion with a [BitConverter].
///
/// Each chunk is joined to the input held back from the chunks before it. The
/// longest prefix that [split] allows is converted with [convert] and added to
/// the output sink, and the rest is held back. [close] converts what is left.
///
/// A prefix is safe to convert on its own if its output, followed by the
/// output of the rest, is the output of the whole input. The default [split]
/// cuts at whole groups of [block] elements, which is safe for the codecs that
/// write each group of input independently.
class ChunkedSink implements Sink<Iterable<int>> {
  /// The converter that converts each safe prefix.
  final BitConverter converter;

  /// The sink that receives the converted output.
  final Sink<Iterable<int>> sink;

  /// The number of input elements in a group that converts on its own, or 0
  /// to hold the whole input until [close].
  final int block;

  /// The padding character of a decoder, if any. Only more padding may follow
  /// a converted prefix that ends with it.
  final int? padding;

  /// The message of the [FormatException] thrown if a partial group is left
  /// at [close], or `null` to convert it.
  final String? partial;

  List<int> _rest = <int>[];
  bool _padded = false;

  // Whether [_rest] is a growable list that [extend] may add to.
  bool _growable = false;

  // With [block] 0: the number of elements of [_rest] in use while it is a
  // byte buffer, and whether a value outside a byte made it a plain list.
  int _size = 0;
  bool _wide = false;

  /// Creates a new [ChunkedSink] instance.
  ///
  /// Parameters:
  /// - [converter] converts each safe prefix of the input.
  /// - [sink] receives the converted output.
  /// - [block] is the number of input elements in a group that converts on
  ///   its own, or 0 to hold the whole input until [close].
  /// - [padding] is the padding character of a decoder, if any.
  /// - [partial] is the message of the [FormatException] thrown if a partial
  ///   group is left at [close], or `null` to convert it.
  ChunkedSink(
    this.converter,
    this.sink, {
    this.block = 1,
    this.padding,
    this.partial,
  });

  /// Returns the length of the prefix of [data] that converts on its own.
  @pragma('vm:prefer-inline')
  int split(List<int> data) {
    final n = data.length;
    return n - n % block;
  }

  /// Converts the [data] from [start] to [end]. It is the end of the input
  /// if [last] is true.
  @pragma('vm:prefer-inline')
  List<int> convert(List<int> data, int start, int end, bool last) {
    if (start == 0 && end == data.length) {
      return converter.convert(data) as List<int>;
    }
    if (data is Uint8List) {
      return converter.convert(Uint8List.sublistView(data, start, end))
          as List<int>;
    }
    return converter.convert(data.sublist(start, end)) as List<int>;
  }

  /// Returns the held-back input followed by the [chunk].
  List<int> join(Iterable<int> chunk) {
    final List<int> data = chunk is List<int> ? chunk : List<int>.of(chunk);
    final rest = _rest;
    final n = rest.length;
    if (n == 0) return data;
    final m = n + data.length;
    final List<int> out = rest is Uint8List && data is Uint8List
        ? Uint8List(m)
        : List<int>.filled(m, 0);
    out.setRange(0, n, rest);
    out.setRange(n, m, data);
    return out;
  }

  /// Holds back the [data] from [start] for the next chunk.
  @pragma('vm:prefer-inline')
  void hold(List<int> data, int start) {
    _rest = data.sublist(start);
    _growable = false;
  }

  /// Adds the [chunk] to the held-back input without converting it: for a
  /// chunk that converting would only hold back too, like more of a run of
  /// spaces that a decoder holds until the run ends.
  ///
  /// The held input grows in place, so a run sent in many small chunks
  /// takes time linear in its length, where [join] would copy it, and the
  /// converter scan it, once per chunk. Not for a [block] of 0.
  void extend(List<int> chunk) {
    if (chunk.isEmpty) return;
    if (!_growable) {
      _rest = List<int>.of(_rest);
      _growable = true;
    }
    _rest.addAll(chunk);
  }

  /// Lets go of the held-back input when the conversion ends, so a closed
  /// sink keeps none of the data it converted.
  ///
  /// The input is dropped, not zeroed: a converter may have passed it on as
  /// its output, as Latin-1 decoding does with valid bytes.
  @pragma('vm:prefer-inline')
  void release() {
    _rest = <int>[];
    _growable = false;
    _size = 0;
    _wide = false;
  }

  /// Adds the [output] of a conversion to the [sink], unless it is empty.
  @pragma('vm:prefer-inline')
  void emit(List<int> output) {
    if (output.isNotEmpty) sink.add(output);
  }

  void _checkPadding(List<int> data, int start) {
    final pad = padding;
    for (int i = start; i < data.length; i++) {
      if (data[i] != pad) {
        throw FormatException('Invalid character after padding');
      }
    }
  }

  @override
  void add(Iterable<int> chunk) {
    if (_padded) {
      _checkPadding(chunk is List<int> ? chunk : List<int>.of(chunk), 0);
      return;
    }
    if (block == 0) {
      _keep(chunk);
      return;
    }
    final data = join(chunk);
    final k = split(data);
    if (k > 0) {
      emit(convert(data, 0, k, false));
      if (padding != null && data[k - 1] == padding) {
        _padded = true;
        _checkPadding(data, k);
        _rest = <int>[];
        return;
      }
    }
    hold(data, k);
  }

  // Holds the [chunk] after the input before it, when [block] is 0. Bytes go
  // into a buffer that doubles as it fills, at one octet each, where a plain
  // list takes a word each; after a value outside a byte, the input is held
  // as a plain list instead.
  void _keep(Iterable<int> chunk) {
    final List<int> data = chunk is List<int> ? chunk : List<int>.of(chunk);
    if (_wide) {
      _rest.addAll(data);
      return;
    }
    int i, x, n = data.length, m = _size + n;
    var rest = _rest;
    if (data is! Uint8List) {
      for (i = 0; i < n; i++) {
        x = data[i];
        if (x < 0 || x > 0xFF) {
          _wide = true;
          _rest = List<int>.of(rest.getRange(0, _size))..addAll(data);
          return;
        }
      }
    }
    if (m > rest.length) {
      i = rest.length << 1;
      final grown = Uint8List(m > i ? m : i);
      grown.setRange(0, _size, rest);
      rest = _rest = grown;
    }
    rest.setRange(_size, m, data);
    _size = m;
  }

  @override
  void close() {
    var rest = _rest;
    if (block == 0 && !_wide && _size > 0) {
      rest = Uint8List.sublistView(rest as Uint8List, 0, _size);
    }
    release();
    if (rest.isNotEmpty) {
      if (partial != null) {
        throw FormatException(partial!);
      }
      emit(convert(rest, 0, rest.length, true));
    }
    sink.close();
  }
}
