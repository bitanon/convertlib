import 'package:convertlib/convertlib.dart';

void main() {
  // The bytes of a key or a certificate, as another library gives them.
  // These are an Ed25519 public key in DER.
  final der = fromHex('302a300506032b6570032100'
      '19bf44096984cdfe8541bac167dc3b96c85086aa30b6b6cb0c5c38ad703166e1');

  // One block of PEM text: the label names what the bytes are.
  final text = toPem(PemData('PUBLIC KEY', der));
  print(text);

  // Back to the label and the bytes. Exactly one block is taken.
  final block = fromPem(text);
  print('label : ${block.label}');
  print('bytes : ${block.bytes.length}');

  // Anything else is refused, with a position and not the text.
  print('other : ${tryFromPem('not a block')}');
}
