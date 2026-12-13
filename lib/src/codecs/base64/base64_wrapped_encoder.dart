// Copyright (c) 2023, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

part of 'base64.dart';

// True only where integers are doubles: dart2js.
const bool _web = identical(0, 0.0);

/// Writes padded Base-64 in lines of [lineLength] characters, separated by
/// [separator], with no separator after the last line.
final class _WrappedEncoder extends Base64Encoder {
  /// The number of characters in a line, a positive multiple of 4.
  final int lineLength;

  /// The character codes written between two lines.
  final List<int> separator;

  const _WrappedEncoder(this.lineLength, this.separator)
      : super(alphabet: _base64EncodingRfc4648, padding: _padding);

  @override
  @pragma('vm:prefer-inline')
  Sink<Iterable<int>> startChunkedConversion(Sink<Iterable<int>> sink) =>
      _WrappedSink(this, sink);

  @override
  @pragma('vm:unsafe:no-bounds-checks')
  Uint8List convert(List<int> input) {
    // In range: [input] is read below [n]. [out] holds [chars] characters
    // and a separator after each line but the last: the loop writes
    // [lineLength] / 4 groups a line, and a separator only after a whole
    // line that more follows, as [lineLength] is a positive multiple of 4.
    // Each table index is 6 bits.
    const table = _base64EncodingRfc4648;
    final int n = input.length;
    final int full = n ~/ 3;
    final int rem = n - full * 3;
    final int chars = (full + (rem == 0 ? 0 : 1)) << 2;
    if (chars == 0) {
      return Uint8List(0);
    }

    final sep = separator;
    final int ll = lineLength;
    final int sl = sep.length;
    final int lines = (chars + ll - 1) ~/ ll;
    final out = Uint8List(chars + (lines - 1) * sl);
    final int line = _web ? ll ~/ 4 : ll >>> 2;

    // One line of groups per pass, then the separator if more follows.
    bool whole;
    int i = 0, j = 0, g = 0, e, k, b0, b1, b2;
    while (g < full) {
      e = g + line;
      whole = e <= full;
      if (!whole) {
        e = full;
      }
      for (; g < e; ++g) {
        b0 = input[i] & 0xFF;
        b1 = input[i + 1] & 0xFF;
        b2 = input[i + 2] & 0xFF;
        i += 3;
        out[j] = table[b0 >>> 2];
        out[j + 1] = table[((b0 & 0x3) << 4) | (b1 >>> 4)];
        out[j + 2] = table[((b1 & 0xF) << 2) | (b2 >>> 6)];
        out[j + 3] = table[b2 & 0x3F];
        j += 4;
      }
      if (whole && (g < full || rem > 0)) {
        for (k = 0; k < sl; k++) {
          out[j++] = sep[k];
        }
      }
    }

    if (rem == 1) {
      b0 = input[i] & 0xFF;
      out[j] = table[b0 >>> 2];
      out[j + 1] = table[((b0 & 0x3) << 4)];
      out[j + 2] = _padding;
      out[j + 3] = _padding;
    }

    if (rem == 2) {
      b0 = input[i] & 0xFF;
      b1 = input[i + 1] & 0xFF;
      out[j] = table[b0 >>> 2];
      out[j + 1] = table[((b0 & 0x3) << 4) | (b1 >>> 4)];
      out[j + 2] = table[(b1 & 0xF) << 2];
      out[j + 3] = _padding;
    }

    return out;
  }
}

/// The sink of a chunked line-wrapped encoding. It converts whole lines, and
/// writes the separator between the outputs of two conversions.
class _WrappedSink extends ChunkedSink {
  final List<int> _separator;
  bool _started = false;

  // The input of the line in progress: the first [_held] bytes of [_line].
  // The encoder uses only the low 8 bits of each element, which is what a
  // byte buffer keeps.
  Uint8List _line = Uint8List(0);
  int _held = 0;

  _WrappedSink(_WrappedEncoder super.converter, super.sink)
      : _separator = converter.separator,
        super(block: converter.lineLength ~/ 4 * 3);

  // A chunk first completes the line in progress. Its whole lines after
  // that convert in place, and the rest is copied once into [_line], which
  // doubles as it fills: a long line sent in many small chunks then takes
  // time linear in its length, where joining copied the held bytes again
  // for every chunk.
  @override
  void add(Iterable<int> chunk) {
    final List<int> data = chunk is List<int> ? chunk : List<int>.of(chunk);
    final int n = data.length;
    int i = 0;
    if (_held > 0) {
      i = block - _held;
      if (i > n) i = n;
      _hold(data, 0, i);
      if (_held < block) return;
      _held = 0;
      emit(convert(_line, 0, block, false));
    }
    final int k = n - (n - i) % block;
    if (k > i) emit(convert(data, i, k, false));
    _hold(data, k, n);
  }

  // Adds the [data] from [start] to [end] to the line in progress.
  @pragma('vm:prefer-inline')
  void _hold(List<int> data, int start, int end) {
    final int m = _held + end - start;
    if (m > _line.length) {
      int size = _line.length * 2;
      if (size < m) size = m;
      if (size > block) size = block;
      final grown = Uint8List(size);
      grown.setRange(0, _held, _line);
      wipe(_line);
      _line = grown;
    }
    _line.setRange(_held, m, data, start);
    _held = m;
  }

  @override
  void close() {
    final line = _line, held = _held;
    _line = Uint8List(0);
    _held = 0;
    try {
      if (held > 0) {
        emit(convert(line, 0, held, true));
      }
    } finally {
      wipe(line);
    }
    super.close();
  }

  @override
  @pragma('vm:prefer-inline')
  void emit(List<int> output) {
    if (output.isEmpty) return;
    if (_started && _separator.isNotEmpty) {
      sink.add(Uint8List.fromList(_separator));
    }
    _started = true;
    sink.add(output);
  }
}
