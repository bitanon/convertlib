import 'dart:convert' as cvt;
import 'dart:math';

import 'package:convertlib/convertlib.dart';
import 'package:test/test.dart';

import 'utils.dart';

List<int> _hex(String hex) => [
      for (int i = 0; i < hex.length; i += 2)
        int.parse(hex.substring(i, i + 2), radix: 16)
    ];

const _crlf = '\r\n';

// Python 3: binascii.b2a_qp(data, istext=True) for input whose line
// breaks are all CRLF, and istext=False otherwise, with soft line breaks
// written as CRLF.
const _standardVectors = <List<String>>[
  ["", ""],
  ["666f6f3d626172", "foo=3Dbar"],
  ["636166c3a9203d2031", "caf=C3=A9 =3D 1"],
  [
    "747261696c696e67207370616365200d0a616e6420746162090d0a656e6420",
    "trailing space=20\r\nand tab=09\r\nend=20"
  ],
  [
    "78787878787878787878787878787878787878787878787878787878787878787878787878787878787878787878787878787878787878787878787878787878787878787878787878787878",
    "xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"
  ],
  [
    "7878787878787878787878787878787878787878787878787878787878787878787878787878787878787878787878787878787878787878787878787878787878787878787878787878787878",
    "xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx=\r\nxx"
  ],
  [
    "787878787878787878787878787878787878787878787878787878787878787878787878787878787878787878787878787878787878787878787878787878787878787878787878787878787878787878787878787878787878787878787878787878787878787878787878787878787878787878787878787878787878787878787878787878787878787878787878787878787878",
    "xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx=\r\nxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"
  ],
  ["610d0a2e0d0a62", "a\r\n=2E\r\nb"],
  ["2e", "=2E"],
  ["2e2e", ".."],
  ["6c696e65310a6c696e65320d6c696e6533", "line1=0Aline2=0Dline3"],
  [
    "0d0a3d3d3d3d3d3d3d3d3d3d3d3d3d3d3d3d3d3d3d3d3d3d3d3d3d3d3d3d3d3d3d3d3d3d3d3d3d3d3d3d0d0a2020202020202020202020202020202020202020202020202020202020202020202020202020202020202020202020202020202020202020202020202020202020202020202020202020202020202020",
    "\r\n=3D=3D=3D=3D=3D=3D=3D=3D=3D=3D=3D=3D=3D=3D=3D=3D=3D=3D=3D=3D=3D=3D=3D=3D=3D=\r\n=3D=3D=3D=3D=3D=3D=3D=3D=3D=3D=3D=3D=3D=3D=3D\r\n                                                                           =\r\n    =20"
  ],
  [
    "0d0a20e9617e3d622ee9203d0d0a3d0d0a095a625a7e5a7e09e93de90962e93d5a613d7e3d2e2e0d0a3d7e2ee909202e0d0a62202ee9e9203d5a5a5a202e0d0a612e0d0a3d3d3d615a7ee92e7e2061616209206261627e2e2e09092ee9e9e97e20095a09e9e9200d0ae9e97e3d09617e09e90d0ae92e2e09097e2e09e920613d7e20203d0d0a092e620d0a2e0d0a7e5a2062e90d0a610d0a20e962092e6220e97e623de9e95a20206209e92e616261",
    "\r\n =E9a~=3Db.=E9 =3D\r\n=3D\r\n\tZbZ~Z~\t=E9=3D=E9\tb=E9=3DZa=3D~=3D..\r\n=3D~.=E9\t .\r\nb .=E9=E9 =3DZZZ .\r\na.\r\n=3D=3D=3DaZ~=E9.~ aab\t bab~..\t\t.=E9=E9=E9~ \tZ\t=E9=E9=20\r\n=E9=E9~=3D\ta~\t=E9\r\n=E9..\t\t~.\t=E9 a=3D~  =3D\r\n\t.b\r\n=2E\r\n~Z b=E9\r\na\r\n =E9b\t.b =E9~b=3D=E9=E9Z  b\t=E9.aba"
  ],
  [
    "0d0a3d205a090d0a613d5a09612ee9e93d623d625a20622e0d0ae92ee9625a097e093de961e92e627e093d5a2e0d0a623d2e20613d7e2ee92e0d0a610d0a3d0d0ae93d0d0a2ee93d0d0a0961e9202e7e200d0a3d610d0a2e7e7e09093d7e61090d0a200d0ae93d202e0d0a5a09e962e93d095a610d0a2e627e096220610d0a2e3d7e61e9090d0a5a3de92e61617e5a0d0a3d3d5a20205ae9e92e6120613d09207e2e2e0d0a7ee90d0a5a7e2ee9620d0a5a3de92e0d0ae9",
    "\r\n=3D Z=09\r\na=3DZ\ta.=E9=E9=3Db=3DbZ b.\r\n=E9.=E9bZ\t~\t=3D=E9a=E9.b~\t=3DZ.\r\nb=3D. a=3D~.=E9.\r\na\r\n=3D\r\n=E9=3D\r\n.=E9=3D\r\n\ta=E9 .~=20\r\n=3Da\r\n.~~\t\t=3D~a=09\r\n=20\r\n=E9=3D .\r\nZ\t=E9b=E9=3D\tZa\r\n.b~\tb a\r\n.=3D~a=E9=09\r\nZ=3D=E9.aa~Z\r\n=3D=3DZ  Z=E9=E9.a a=3D\t ~..\r\n~=E9\r\nZ~.=E9b\r\nZ=3D=E9.\r\n=E9"
  ],
  [
    "0d0a625a0d0a615a3d5a207e0d0a7e205ae9617e62e93d202e625a3d0961200d0a0d0a5a5a20200d0a3d3d7e20095a207e0d0a61096262205ae9625a627e092e5a3de93d6209096261206161e93d62090d0a612e62092e6162207e5a3d207e2e3d615a62627e7e09615ae97e2e092e5a5a7e3d7e0909e93de95a5a09625a622e613d5a20092e2e207e625a5a0d0a0d0a203d2e2e205a09612e3d0d0a3d615ae961205a62e9e97e7ee97e7e20",
    "\r\nbZ\r\naZ=3DZ ~\r\n~ Z=E9a~b=E9=3D .bZ=3D\ta=20\r\n\r\nZZ =20\r\n=3D=3D~ \tZ ~\r\na\tbb Z=E9bZb~\t.Z=3D=E9=3Db\t\tba aa=E9=3Db=09\r\na.b\t.ab ~Z=3D ~.=3DaZbb~~\taZ=E9~.\t.ZZ~=3D~\t\t=E9=3D=E9ZZ\tbZb.a=3DZ \t.. ~bZZ\r\n\r\n =3D.. Z\ta.=3D\r\n=3DaZ=E9a Zb=E9=E9~~=E9~~=20"
  ],
  [
    "0d0a0d0a3d20090d0ae909e90d0a5a3d7e0d0a2e0d0a3d207e613d5a3d5a3d0920090d0a095a7e613de90d0a3d615a3d7e093de93d20092e622061e92e623d2e20622020e93d0d0a207e612e200909205a7e09e9090d0a0d0a6262617e09207e2e613d3d20207e093d61205ae962617e2e612e610d0a6120206109e97e62e90d0a7e3d625a2009e95a3d09095a7e203d5a5a095a7ee920202e61e961203d5a7e7e0d0a5a0d0a62e9e90d0a203de92e207e",
    "\r\n\r\n=3D =09\r\n=E9\t=E9\r\nZ=3D~\r\n=2E\r\n=3D ~a=3DZ=3DZ=3D\t =09\r\n\tZ~a=3D=E9\r\n=3DaZ=3D~\t=3D=E9=3D \t.b a=E9.b=3D. b  =E9=3D\r\n ~a. \t\t Z~\t=E9=09\r\n\r\nbba~\t ~.a=3D=3D  ~\t=3Da Z=E9ba~.a.a\r\na  a\t=E9~b=E9\r\n~=3DbZ \t=E9Z=3D\t\tZ~ =3DZZ\tZ~=E9  .a=E9a =3DZ~~\r\nZ\r\nb=E9=E9\r\n =3D=E9. ~"
  ],
  [
    "0d0a617e202e205a203d20e95a7e3d2e0d0a610d0a5a09627e7e0d0ae92e3d3d61e92e61e96220200d0a613d62617e617e0d0a090d0a2e3d20097ee92ee90d0a7e2e615a7e62205a5a200d0a2e62205a093d615a622e61090d0ae920623d0d0a622e3d5a205a2e5a207e5a5a3d62e95a200d0a5a7ee92e092062093d2061e9617e3d095ae9e90d0a2e5a0d0a3d5a5a09625a0d0a0d0a620d0a5a2e61622e5a20617e62e920092062612e2ee92e7e20e92e7e",
    "\r\na~ . Z =3D =E9Z~=3D.\r\na\r\nZ\tb~~\r\n=E9.=3D=3Da=E9.a=E9b =20\r\na=3Dba~a~\r\n=09\r\n.=3D \t~=E9.=E9\r\n~.aZ~b ZZ=20\r\n.b Z\t=3DaZb.a=09\r\n=E9 b=3D\r\nb.=3DZ Z.Z ~ZZ=3Db=E9Z=20\r\nZ~=E9.\t b\t=3D a=E9a~=3D\tZ=E9=E9\r\n.Z\r\n=3DZZ\tbZ\r\n\r\nb\r\nZ.ab.Z a~b=E9 \t ba..=E9.~ =E9.~"
  ],
  [
    "0d0a20620d0a2e3d61622062095a7e09e9200920207e7e7e0d0a093d61627ee95a0d0a620d0a7e622e09202e5ae90d0a5ae9e9610d0a0d0a613d610d0a3de95a7e3d7e7e5ae90961205a2e202e2e7e5a6209612e097e612e200d0a7e7e200d0a090d0a093d0d0a20620d0ae97e0d0a617e6220e97e623d622e7e202e61620d0a6261092ee95a625a625a09200d0a7e62615a3d7e0d0a3d3d0d0a092e5a09205ae95a613d6161e93d093d3d5a20e93d6120615ae9",
    "\r\n b\r\n.=3Dab b\tZ~\t=E9 \t  ~~~\r\n\t=3Dab~=E9Z\r\nb\r\n~b.\t .Z=E9\r\nZ=E9=E9a\r\n\r\na=3Da\r\n=3D=E9Z~=3D~~Z=E9\ta Z. ..~Zb\ta.\t~a.=20\r\n~~=20\r\n=09\r\n\t=3D\r\n b\r\n=E9~\r\na~b =E9~b=3Db.~ .ab\r\nba\t.=E9ZbZbZ\t=20\r\n~baZ=3D~\r\n=3D=3D\r\n\t.Z\t Z=E9Za=3Daa=E9=3D\t=3D=3DZ =E9=3Da aZ=E9"
  ],
];

// Python 3: binascii.b2a_qp(data, istext=False), with soft line breaks
// written as CRLF.
const _binaryVectors = <List<String>>[
  ["", ""],
  ["610d0a62", "a=0D=0Ab"],
  [
    "7878787878787878787878787878787878787878787878787878787878787878787878787878787878787878787878787878787878787878787878787878787878787878787878787878787878",
    "xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx=\r\nxx"
  ],
  [
    "000102030405060708090a0b0c0d0e0f101112131415161718191a1b1c1d1e1f202122232425262728292a2b2c2d2e2f303132333435363738393a3b3c3d3e3f404142434445464748494a4b4c4d4e4f505152535455565758595a5b5c5d5e5f606162636465666768696a6b6c6d6e6f707172737475767778797a7b7c7d7e7f808182838485868788898a8b8c8d8e8f909192939495969798999a9b9c9d9e9fa0a1a2a3a4a5a6a7a8a9aaabacadaeafb0b1b2b3b4b5b6b7b8b9babbbcbdbebfc0c1c2c3c4c5c6c7c8c9cacbcccdcecfd0d1d2d3d4d5d6d7d8d9dadbdcdddedfe0e1e2e3e4e5e6e7e8e9eaebecedeeeff0f1f2f3f4f5f6f7f8f9fafbfcfdfeff",
    "=00=01=02=03=04=05=06=07=08\t=0A=0B=0C=0D=0E=0F=10=11=12=13=14=15=16=17=18=\r\n=19=1A=1B=1C=1D=1E=1F !\"#\$%&'()*+,-./0123456789:;<=3D>?@ABCDEFGHIJKLMNOPQRS=\r\nTUVWXYZ[\\]^_`abcdefghijklmnopqrstuvwxyz{|}~=7F=80=81=82=83=84=85=86=87=88=\r\n=89=8A=8B=8C=8D=8E=8F=90=91=92=93=94=95=96=97=98=99=9A=9B=9C=9D=9E=9F=A0=A1=\r\n=A2=A3=A4=A5=A6=A7=A8=A9=AA=AB=AC=AD=AE=AF=B0=B1=B2=B3=B4=B5=B6=B7=B8=B9=BA=\r\n=BB=BC=BD=BE=BF=C0=C1=C2=C3=C4=C5=C6=C7=C8=C9=CA=CB=CC=CD=CE=CF=D0=D1=D2=D3=\r\n=D4=D5=D6=D7=D8=D9=DA=DB=DC=DD=DE=DF=E0=E1=E2=E3=E4=E5=E6=E7=E8=E9=EA=EB=EC=\r\n=ED=EE=EF=F0=F1=F2=F3=F4=F5=F6=F7=F8=F9=FA=FB=FC=FD=FE=FF"
  ],
  [
    "4d26588f607c4a9ea69410f85c7d92e8933eb2c4295c847ada47ba29813510ca52af525cbb735bc15c54650b1fdba05d92f9da493621077fc527aeb8339d05d688f1d22c561d23f1ccd3e39162c7174ccac2313839c1622951755f7fed64cfc3fcd9c44eda7d03e3cb65d8dd8af995a59e920ea60886f942",
    "M&X=8F`|J=9E=A6=94=10=F8\\}=92=E8=93>=B2=C4)\\=84z=DAG=BA)=815=10=CAR=AFR\\=BB=\r\ns[=C1\\Te=0B=1F=DB=A0]=92=F9=DAI6!=07=7F=C5'=AE=B83=9D=05=D6=88=F1=D2,V=1D#=\r\n=F1=CC=D3=E3=91b=C7=17L=CA=C2189=C1b)Qu_=7F=EDd=CF=C3=FC=D9=C4N=DA}=03=E3=\r\n=CBe=D8=DD=8A=F9=95=A5=9E=92=0E=A6=08=86=F9B"
  ],
  [
    "27aa9ed15b72622020bf179190c068e27ce45dde3be573bf24fcdae0e8c25071b71c2a5e8892c42a020a9541095fa966c1d31a02773d508b58230ff65738a10c57b74c91aa875991d7248d3168ee9d80ce2ad0aedb82d0f242781fc5ff2e4de9080dbc26db78f8c547e85df05dc338d5bd892502ca8ad325",
    "'=AA=9E=D1[rb  =BF=17=91=90=C0h=E2|=E4]=DE;=E5s=BF\$=FC=DA=E0=E8=C2Pq=B7=1C*=\r\n^=88=92=C4*=02=0A=95A\t_=A9f=C1=D3=1A=02w=3DP=8BX#=0F=F6W8=A1=0CW=B7L=91=AA=\r\n=87Y=91=D7\$=8D1h=EE=9D=80=CE*=D0=AE=DB=82=D0=F2Bx=1F=C5=FF.M=E9=08=0D=BC&=\r\n=DBx=F8=C5G=E8]=F0]=C38=D5=BD=89%=02=CA=8A=D3%"
  ],
  [
    "461a044c77dc80290fd747af1f6d152c4d30cce16c3d26f5c628da3ae19ee07dbad6b75587d964bf10f87a52a0e09d39162f21270dd7b621846646c96c4989e62dfc5d1c77662a83e9e29223e3c3e25a8a1d665ad0eecc02b66fb3215f7962dba07ca2ecce4051fa50590a4c94a6927ecb8481a76b5c0c77",
    "F=1A=04Lw=DC=80)=0F=D7G=AF=1Fm=15,M0=CC=E1l=3D&=F5=C6(=DA:=E1=9E=E0}=BA=D6=\r\n=B7U=87=D9d=BF=10=F8zR=A0=E0=9D9=16/!'=0D=D7=B6!=84fF=C9lI=89=E6-=FC]=1Cwf*=\r\n=83=E9=E2=92#=E3=C3=E2Z=8A=1DfZ=D0=EE=CC=02=B6o=B3!_yb=DB=A0|=A2=EC=CE@Q=FA=\r\nPY=0AL=94=A6=92~=CB=84=81=A7k\\=0Cw"
  ],
  [
    "0f5268107601d597cd47e6ad94f46d2ee2d500f9560080ab2503142c432840b8e2d6ec0b869718c405469d05c8bae780ec80f9537e37cfea5048c5668791b29bb121c11aa8569e7e00f71e9508240728764c5260c115fc01321f7c36bf4844bd28c2d7378942f011b90e3bb659c3b77871d07a7d3bca7af8",
    "=0FRh=10v=01=D5=97=CDG=E6=AD=94=F4m.=E2=D5=00=F9V=00=80=AB%=03=14,C(@=B8=E2=\r\n=D6=EC=0B=86=97=18=C4=05F=9D=05=C8=BA=E7=80=EC=80=F9S~7=CF=EAPH=C5f=87=91=\r\n=B2=9B=B1!=C1=1A=A8V=9E~=00=F7=1E=95=08\$=07(vLR`=C1=15=FC=012=1F|6=BFHD=BD(=\r\n=C2=D77=89B=F0=11=B9=0E;=B6Y=C3=B7xq=D0z};=CAz=F8"
  ],
];

// Python 3: email.quoprimime.header_encode(data), without the
// `=?utf-8?q?` and `?=` around it.
const _headerVectors = <List<String>>[
  ["", ""],
  ["48656c6c6f20576f726c64", "Hello_World"],
  ["636166c3a9", "caf=C3=A9"],
  ["615f623f633d642065", "a=5Fb=3Fc=3Dd_e"],
  [
    "212a2b2d2f2022232425262728292c2e3a3b3c3e405b5c5d5e607b7c7d7e",
    "!*+-/_=22=23=24=25=26=27=28=29=2C=2E=3A=3B=3C=3E=40=5B=5C=5D=5E=60=7B=7C=7D=7E"
  ],
  [
    "f3dac2a6a07743cf7729e0066211125c605f7fe226232ee7dc971a75cb64f30b9fc77cadce410964",
    "=F3=DA=C2=A6=A0wC=CFw=29=E0=06b=11=12=5C=60=5F=7F=E2=26=23=2E=E7=DC=97=1Au=CBd=F3=0B=9F=C7=7C=AD=CEA=09d"
  ],
  [
    "8a7af407bc5611fad4a0e81339d07276e9ea43938078b570477d7d2d04d8ee35e8178fb1d0df3fb9",
    "=8Az=F4=07=BCV=11=FA=D4=A0=E8=139=D0rv=E9=EAC=93=80x=B5pG=7D=7D-=04=D8=EE5=E8=17=8F=B1=D0=DF=3F=B9"
  ],
  [
    "a7de34e4934487bf1675f97ad0f47656f241c2d3d71347894c32f2c541d9b8852af2d67573e146a0",
    "=A7=DE4=E4=93D=87=BF=16u=F9z=D0=F4vV=F2A=C2=D3=D7=13G=89L2=F2=C5A=D9=B8=85*=F2=D6us=E1F=A0"
  ],
  [
    "179339f6535854ded9c79d429b3bbd1c51d89043e1c9776b75f399f2ce4a3263f458cf8641ac17b3",
    "=17=939=F6SXT=DE=D9=C7=9DB=9B=3B=BD=1CQ=D8=90C=E1=C9wku=F3=99=F2=CEJ2c=F4X=CF=86A=AC=17=B3"
  ],
];

/// Checks the rules of RFC 2045, section 6.7, on the [encoded] output of
/// [QuotedPrintableCodec.standard] or [QuotedPrintableCodec.binary].
void expectRfc2045(String encoded, {String reason = ''}) {
  final lines = encoded.split(_crlf);
  for (int i = 0; i < lines.length; i++) {
    final line = lines[i];
    final at = '$reason, line $i: ${cvt.jsonEncode(line)}';
    // (5) lines are at most 76 characters, the soft break `=` included
    expect(line.length, lessThanOrEqualTo(76), reason: at);
    // only printable ASCII, space and tab; no bare CR or LF
    for (final c in line.codeUnits) {
      expect(c == 0x09 || (c >= 0x20 && c <= 0x7E), isTrue, reason: at);
    }
    // (3) no space or tab at the end of a line
    if (line.isNotEmpty) {
      expect(line.endsWith(' ') || line.endsWith('\t'), isFalse, reason: at);
    }
    // every `=` starts an escape of 2 uppercase hexadecimal digits, or is
    // the soft line break at the end
    final escapes = RegExp(r'=([0-9A-F]{2})?').allMatches(line);
    for (final m in escapes) {
      if (m.group(1) == null) {
        expect(m.end, line.length, reason: at);
      }
    }
  }
}

void main() {
  group('parameter overrides', () {
    final input = cvt.utf8.encode('a b\r\nc');
    test('codec: beats binary and header when encoding', () {
      expect(
        toQuotedPrintable(input,
            binary: true, header: true, codec: QuotedPrintableCodec.standard),
        'a b\r\nc',
      );
      expect(
        toQuotedPrintableBytes(input,
            header: true, codec: QuotedPrintableCodec.binary),
        'a b=0D=0Ac'.codeUnits,
      );
    });

    test('header beats binary', () {
      expect(
          toQuotedPrintable(input, binary: true, header: true), 'a_b=0D=0Ac');
    });

    test('codec: beats header when decoding', () {
      expect(
        fromQuotedPrintable('a_b',
            header: true, codec: QuotedPrintableCodec.standard),
        'a_b'.codeUnits,
      );
      expect(
        tryFromQuotedPrintable('a_b', codec: QuotedPrintableCodec.header),
        'a b'.codeUnits,
      );
    });
  });

  group('encoding <-> decoding', () {
    final codecs = {
      'standard': QuotedPrintableCodec.standard,
      'binary': QuotedPrintableCodec.binary,
      'header': QuotedPrintableCodec.header,
    };
    codecs.forEach((name, codec) {
      test('$name, random bytes', () {
        for (int n = 0; n < 100; n++) {
          final input = randomBytes(n);
          final text = toQuotedPrintable(input, codec: codec);
          expect(fromQuotedPrintable(text, codec: codec), input,
              reason: 'length $n');
        }
      });
    });

    test('standard, text with CRLF, spaces and dots', () {
      final random = Random();
      const pool = [0x61, 0x20, 0x09, 0x2E, 0x3D, 0x0D, 0x0A, 0xE9];
      for (int n = 0; n < 300; n++) {
        final input = [
          for (int i = 0; i < n; i++) pool[random.nextInt(pool.length)]
        ];
        final text = toQuotedPrintable(input);
        expect(fromQuotedPrintable(text), input, reason: '$input');
        expectRfc2045(text, reason: '$input');
      }
    });
  });

  group('encoding', () {
    test('standard matches Python', () {
      for (final v in _standardVectors) {
        final input = _hex(v[0]);
        expect(toQuotedPrintable(input), v[1], reason: v[0]);
        expectRfc2045(v[1], reason: v[0]);
      }
    });

    test('binary matches Python', () {
      for (final v in _binaryVectors) {
        expect(toQuotedPrintable(_hex(v[0]), binary: true), v[1], reason: v[0]);
      }
    });

    test('header matches Python', () {
      for (final v in _headerVectors) {
        expect(toQuotedPrintable(_hex(v[0]), header: true), v[1], reason: v[0]);
      }
    });

    test('RFC 2045 rules', () {
      String qp(String s) => toQuotedPrintable(s.codeUnits);
      // (1) `=` and bytes outside printable ASCII are escaped, uppercase
      expect(qp('a=b'), 'a=3Db');
      expect(qp('ÿ\u0000'), '=FF=00');
      // (3) a space or tab is escaped only where it ends a line
      expect(qp('a b\tc'), 'a b\tc');
      expect(qp('a \r\nb\t'), 'a=20\r\nb=09');
      // (4) CRLF is a line break; a lone CR or LF is escaped
      expect(qp('a\rb\nc\r\n'), 'a=0Db=0Ac\r\n');
      // (5) lines of at most 76 characters
      expect(qp('x' * 76), 'x' * 76);
      expect(qp('x' * 77), '${'x' * 75}=\r\nxx');
      expect(qp('${'x' * 73}='), '${'x' * 73}=3D');
      expect(qp('${'x' * 74}='), '${'x' * 74}=\r\n=3D');
      expect(qp('${'x' * 74}=\r\nx'), '${'x' * 74}=\r\n=3D\r\nx');
      // a line of a single `.` is escaped, as it ends an SMTP message
      expect(qp('.'), '=2E');
      expect(qp('a\r\n.\r\nb'), 'a\r\n=2E\r\nb');
      expect(qp('.a\r\na.'), '.a\r\na.');
    });

    test('binary escapes CRLF', () {
      expect(
          toQuotedPrintable('a\r\nb '.codeUnits, binary: true), 'a=0D=0Ab=20');
    });

    test('header writes a space as _ and escapes ? and _', () {
      expect(toQuotedPrintable('a b?c_d=e'.codeUnits, header: true),
          'a_b=3Fc=5Fd=3De');
      expect(
          toQuotedPrintable(List.filled(100, 0x61), header: true), 'a' * 100);
    });

    test('values outside 0..255 use their low 8 bits', () {
      expect(toQuotedPrintable([0x141, -1]), 'A=FF');
    });

    test('toQuotedPrintableBytes gives the same characters', () {
      final input = randomBytes(300);
      for (final binary in [false, true]) {
        expect(
          String.fromCharCodes(toQuotedPrintableBytes(input, binary: binary)),
          toQuotedPrintable(input, binary: binary),
        );
      }
    });
  });

  group('decoding', () {
    test('Python vectors decode back', () {
      for (final v in [..._standardVectors, ..._binaryVectors]) {
        expect(fromQuotedPrintable(v[1]), _hex(v[0]), reason: v[0]);
      }
      for (final v in _headerVectors) {
        expect(fromQuotedPrintable(v[1], header: true), _hex(v[0]),
            reason: v[0]);
      }
    });

    // Python 3 binascii.a2b_qp and quopri.decodestring agree on each of
    // these.
    const python = {
      '=41=42': 'AB',
      '=4a=4B': 'JK',
      'a=\r\nb': 'ab',
      'a=\nb': 'ab',
      'abc=': 'abc',
      'a b': 'a b',
      '=\r\n': '',
      'a\rb': 'a\rb',
      'x =\r\ny': 'x y',
      'caf=C3=A9': 'cafÃ©',
      // a malformed `=` is kept as it is
      '=4': '=4',
      '=G1': '=G1',
      'a=x': 'a=x',
      '= a': '= a',
      '=4=41': '=4A',
    };
    python.forEach((input, output) {
      test('${cvt.jsonEncode(input)} => ${cvt.jsonEncode(output)}', () {
        expect(fromQuotedPrintable(input), output.codeUnits);
      });
    });

    // Python keeps these spaces, but RFC 2045, section 6.7, rule (3) says a
    // decoder must delete the spaces and tabs at the end of a line, and so
    // also after the `=` of a soft line break.
    const rfc = {
      'a  \r\nb': 'a\r\nb',
      'a\t \nb': 'a\nb',
      'a  ': 'a',
      'a=  \r\nb': 'ab',
      'a= \t\nb': 'ab',
      'abc=  ': 'abc',
      // RFC 2045, section 6.7, note (2): keep the `=` and the character
      // after it. Python drops the second `=`.
      '==41': '==41',
      // a CR alone is not a line break, so `=` and the CR are kept
      '=\r': '=\r',
      'a= \rb': 'a= \rb',
    };
    rfc.forEach((input, output) {
      test('${cvt.jsonEncode(input)} => ${cvt.jsonEncode(output)} (RFC)', () {
        expect(fromQuotedPrintable(input), output.codeUnits);
      });
    });

    test('header reads _ as a space and has no soft line breaks', () {
      expect(fromQuotedPrintable('a_b=5F=3f', header: true), 'a b_?'.codeUnits);
      expect(
          fromQuotedPrintable('a=\r\nb ', header: true), 'a=\r\nb '.codeUnits);
      expect(fromQuotedPrintable('==41', header: true), '==41'.codeUnits);
    });

    test('control and non-ASCII characters are kept', () {
      expect(fromQuotedPrintable('\u0000\u007fé'), [0, 0x7F, 0xE9]);
    });
  });

  group('invalid input', () {
    for (final codec in [
      QuotedPrintableCodec.standard,
      QuotedPrintableCodec.header,
    ]) {
      test('a character above U+00FF throws', () {
        expect(() => fromQuotedPrintable('aĀ', codec: codec),
            throwsFormatException);
        expect(() => fromQuotedPrintable('=Ā', codec: codec),
            throwsFormatException);
        expect(tryFromQuotedPrintable('€', codec: codec), isNull);
        expect(() => codec.decoder.convert([-1]), throwsFormatException);
      });
    }
  });

  group('differential', () {
    test('standard decodes like dart:convert UTF-8 text survives', () {
      const text = 'Grüße, ½ — “quoted” = printable…\r\n'
          'The second line has a trailing space \r\n.\r\n';
      final encoded = toQuotedPrintable(cvt.utf8.encode(text));
      expectRfc2045(encoded);
      expect(cvt.utf8.decode(fromQuotedPrintable(encoded)), text);
    });
  });
}
