// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'nfc_tables.dart';

// Text falls into segments. A segment starts with a character that nothing
// attaches to the text before it, and holds everything up to the next such
// character. Each segment is normalized alone, as in section 9 of UAX #15.
//
// [_skip] finds the next segment that may not be in NFC, and only that one is
// taken apart, put in order and composed again. The tables say what each
// character does, see [nfcBlocks].

/// Returns the [text] in Normalization Form C, or [text] itself if the scan
/// finds nothing to do.
String normalizeNfc(String text) {
  int p, q;
  final len = text.length;
  p = _skip(text, 0);
  if (p == len) {
    return text;
  }
  final out = _Composer(len);
  out.copy(text, 0, p);
  while (p < len) {
    q = out.segment(text, p);
    p = _skip(text, q);
    out.copy(text, q, p);
  }
  return out.toString();
}

/// What the character [c] does, as [nfcBlocks] describes.
@pragma('vm:prefer-inline')
int _info(int c) => c > nfcLast
    ? 0
    : nfcBlocks.codeUnitAt((nfcIndex.codeUnitAt(c >>> 5) << 5) | (c & 31));

/// The code point at [p]. A surrogate that is not part of a pair stands for
/// itself.
@pragma('vm:prefer-inline')
int _codePoint(String text, int p) {
  int x, y;
  x = text.codeUnitAt(p);
  if ((x & 0xFC00) == 0xD800 && p + 1 < text.length) {
    y = text.codeUnitAt(p + 1);
    if ((y & 0xFC00) == 0xDC00) {
      return 0x10000 + (((x & 0x3FF) << 10) | (y & 0x3FF));
    }
  }
  return x;
}

/// Returns the start of the first segment at or after [p] that may not be in
/// NFC, or the length of [text] if there is none. A segment starts at [p].
int _skip(String text, int p) {
  int x, v, last = 0, start = p;
  final len = text.length;
  while (p < len) {
    x = text.codeUnitAt(p);
    if (x < 0x300) {
      start = p++;
      last = 0;
      continue;
    }
    if ((x & 0xF800) == 0xD800) x = _codePoint(text, p);
    v = _info(x);
    if (v == 0 || (v >= 0x200 && v.isEven)) {
      start = p;
      last = 0;
    } else if (v >= 0x100 || v < last) {
      // It may attach to what is before, has to be taken apart, or is a mark
      // in the wrong place.
      return start;
    } else {
      last = v;
    }
    p += x > 0xFFFF ? 2 : 1;
  }
  return len;
}

/// Collects the output, and normalizes one segment at a time.
class _Composer {
  /// The characters of the segment: the code point, and its combining class
  /// above bit 21.
  Uint32List _points = Uint32List(16);
  int _count = 0;

  /// The UTF-16 units of the output.
  Uint16List _units;
  int _length = 0;

  _Composer(int length) : _units = Uint16List(length + 16);

  @override
  String toString() => String.fromCharCodes(_units, 0, _length);

  /// Makes room for [n] more units.
  void _reserve(int n) {
    n += _length;
    if (n > _units.length) {
      _units = Uint16List(n + (n >>> 1))..setRange(0, _length, _units);
    }
  }

  /// Adds the units of [text] from [p] to [end] as they are.
  void copy(String text, int p, int end) {
    _reserve(end - p);
    while (p < end) {
      _units[_length++] = text.codeUnitAt(p++);
    }
  }

  /// Adds the segment of [text] that starts at [p] in NFC, and returns where
  /// it ends.
  int segment(String text, int p) {
    int i, x, v;
    _count = 0;
    do {
      x = _codePoint(text, p);
      v = _info(x);
      if (v < 0x200) {
        if (v == 0 && _count > 0) break;
        _add(x, v);
      } else {
        if (v.isEven && _count > 0) break;
        _addParts((v - 0x200) >>> 1);
      }
      p += x > 0xFFFF ? 2 : 1;
    } while (p < text.length);

    _order();
    _compose();

    _reserve(_count << 1);
    for (i = 0; i < _count; i++) {
      x = _points[i];
      if (x > 0xFFFF) {
        x -= 0x10000;
        _units[_length++] = 0xD800 | (x >>> 10);
        x = 0xDC00 | (x & 0x3FF);
      }
      _units[_length++] = x;
    }
    return p;
  }

  /// Adds the character [x] without parts, whose [_info] is [v].
  void _add(int x, int v) {
    if (_count == _points.length) {
      _points = Uint32List(_count << 1)..setRange(0, _count, _points);
    }
    if (v >= 0x100) {
      v = nfcSeconds.codeUnitAt((v & 0xFF) << 2);
    }
    _points[_count++] = (v << 21) | x;
  }

  /// Adds the full decomposition at [p] in [nfcParts].
  void _addParts(int p) {
    int x;
    final end = p + 1 + nfcParts.codeUnitAt(p);
    p++;
    while (p < end) {
      x = _codePoint(nfcParts, p);
      _add(x, _info(x));
      p += x > 0xFFFF ? 2 : 1;
    }
  }

  /// Sorts each run of marks by combining class. Marks of one class keep
  /// their order.
  void _order() {
    int i, j, x, start = 0;
    for (i = 0; i <= _count; i++) {
      if (i < _count && _points[i] >>> 21 != 0) continue;
      if (i - start > 32) {
        _countingSort(start, i);
      } else {
        for (start++; start < i; start++) {
          x = _points[start];
          for (j = start; j > 0; j--) {
            if (_points[j - 1] >>> 21 <= x >>> 21) break;
            _points[j] = _points[j - 1];
          }
          _points[j] = x;
        }
      }
      start = i + 1;
    }
  }

  /// Sorts a long run in one pass, so that a text of many marks does not take
  /// time by the square of their number.
  void _countingSort(int start, int end) {
    int i, n, at = start;
    final next = Uint32List(256);
    final run = _points.sublist(start, end);
    for (i = 0; i < run.length; i++) {
      next[run[i] >>> 21]++;
    }
    for (i = 0; i < 256; i++) {
      n = next[i];
      next[i] = at;
      at += n;
    }
    for (i = 0; i < run.length; i++) {
      _points[next[run[i] >>> 21]++] = run[i];
    }
  }

  /// Composes each character with the last one of class 0 before it, unless a
  /// character of the same or a higher class is between them.
  void _compose() {
    int i, x, c, whole, starter = -1, last = 0, n = 0;
    for (i = 0; i < _count; i++) {
      x = _points[i] & 0x1FFFFF;
      c = _points[i] >>> 21;
      if (starter >= 0 && (last == 0 || last < c)) {
        whole = _pair(_points[starter], x);
        if (whole != 0) {
          _points[starter] = whole;
          continue;
        }
      }
      if (c == 0) starter = n;
      last = c;
      _points[n++] = x;
    }
    _count = n;
  }

  /// The character that [a] and [b] form together, or 0.
  static int _pair(int a, int b) {
    int v, lo, hi, mid, x;

    // Hangul syllables follow from their parts: a leading consonant and a
    // vowel, then a trailing consonant.
    if (b >= 0x1161 && b <= 0x1175) {
      return a >= 0x1100 && a <= 0x1112
          ? 0xAC00 + ((a - 0x1100) * 21 + b - 0x1161) * 28
          : 0;
    }
    if (b >= 0x11A8 && b <= 0x11C2) {
      return a >= 0xAC00 && a <= 0xD7A3 && (a - 0xAC00) % 28 == 0
          ? a + b - 0x11A7
          : 0;
    }

    v = _info(b);
    if (v < 0x100 || v >= 0x200 || a > 0x1FFFF) return 0;
    v = (v & 0xFF) << 2;
    lo = nfcSeconds.codeUnitAt(a < 0x10000 ? v + 1 : v + 2);
    hi = nfcSeconds.codeUnitAt(a < 0x10000 ? v + 2 : v + 3);
    while (lo < hi) {
      mid = (lo + hi) >>> 1;
      x = nfcPairs.codeUnitAt(mid << 1);
      if (x == a & 0xFFFF) {
        return (a & 0x10000) | nfcPairs.codeUnitAt((mid << 1) + 1);
      }
      if (x < a & 0xFFFF) {
        lo = mid + 1;
      } else {
        hi = mid;
      }
    }
    return 0;
  }
}
