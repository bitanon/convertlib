// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'codecs/nfc/nfc.dart';

/// Converts a [String] to Unicode Normalization Form C ([UAX #15][uax15]).
///
/// Unicode can write one text in several ways: `é` is one character, or an
/// `e` followed by a combining accent. They look the same, but they are
/// different strings with different bytes. This function gives them one form,
/// the shorter one, so that a comparison, a search or a hash treats them as
/// the same text:
///
/// ```dart
/// 'caf\u00E9' == 'cafe\u0301'; // false
/// toNfc('caf\u00E9') == toNfc('cafe\u0301'); // true
/// ```
///
/// Parameters:
/// - [input] is the text to normalize. Most text is in this form already, and
///   then comes back without a copy.
///
/// It never throws. A surrogate that is not part of a pair stays as it is.
///
/// This is not reversible, and only merges ways to write the same character.
/// Letters of another case or width, ligatures and letters that only look
/// alike stay different.
///
/// It uses the data of Unicode 18.0. Another version gives the same output for
/// every character that both versions know. A character that a version does not
/// know stays as it is there, and may change in a later one.
///
/// [uax15]: https://www.unicode.org/reports/tr15/
///
/// {@category Text encodings}
String toNfc(String input) => normalizeNfc(input);
