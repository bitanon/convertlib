import 'package:convertlib/convertlib.dart';

import 'harness.dart';

void pemApi() {
  section('PEM');
  final input = PemData('PUBLIC KEY', data);
  run('PemData.validate', () => input.validate());
  final text = run('toPem', () => toPem(input));
  if (text == null) return;
  final parsed = run('fromPem', () => fromPem(text));
  if (parsed == null) return;
  check('PemData.label', parsed.label, input.label);
  check('PemData.bytes', parsed.bytes.join(','), input.bytes.join(','));
  check('pem codec', pem.encode(pem.decode(text)), text);
  const codec = PemCodec();
  check('PemCodec', codec.encoder.convert(codec.decoder.convert(text)), text);
  check('PemEncoder/Decoder',
      const PemEncoder().convert(const PemDecoder().convert(text)), text);
  check('tryFromPem', tryFromPem(text)?.label, input.label);
  check('tryFromPem invalid', tryFromPem('no block'), null);
  check('empty label', fromPem(toPem(PemData('', data))).label, '');
  check('folded text', fromPem(text.replaceAll('\n', '\r\n\t')).label,
      input.label);

  // misuse must be reported, not swallowed
  checkThrows<FormatException>('fromPem invalid', () => fromPem('no block'));
  checkThrows<FormatException>('fromPem other END label',
      () => fromPem(text.replaceAll('END PUBLIC', 'END PRIVATE')));
  checkThrows<ArgumentError>(
      'validate rejects a bad label', () => PemData('a--b', data).validate());
  checkThrows<ArgumentError>(
      'toPem rejects a bad label', () => toPem(PemData(' KEY', data)));
}
