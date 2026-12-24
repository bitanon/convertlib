import 'package:convertlib/convertlib.dart';

void main() {
  // Two keyboards can write the same word in two ways
  const one = 'caf\u00E9'; // one character for the last letter
  const two = 'cafe\u0301'; // an "e", then an accent that joins it

  print('they look alike : $one $two');
  print('but are equal   : ${one == two}');
  print('bytes of one    : ${toHex(toUtf8(one))}');
  print('bytes of two    : ${toHex(toUtf8(two))}');

  // In Normalization Form C, both are the same text
  print('after toNfc     : ${toNfc(one) == toNfc(two)}');
  print('bytes of both   : ${toHex(toUtf8(toNfc(two)))}');
}
