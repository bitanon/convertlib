## 🚀 Benchmarks

### Libraries

- **Convertlib** : https://pub.dev/packages/convertlib
- **Base Codecs** : https://pub.dev/packages/base_codecs
- **Base32** : https://pub.dev/packages/base32
- **Base X** : https://pub.dev/packages/base_x
- **Convert** : https://pub.dev/packages/convert
- **Hex** : https://pub.dev/packages/hex
- **PointyCastle** : https://pub.dev/packages/pointycastle
- **Dart Convert** : https://api.dart.dev/stable/dart-convert/dart-convert-library.html

> UTF-8 throughput is measured per source code point, not per byte.
> Crypt throughput is measured per character of the hash string.
> Base-36, Base-58 and Base-62 are quadratic in the input size, so they are measured only up to 1KB; larger cells are left empty.

### Encoding

<table>
<thead>
  <tr>
    <th>Codec</th>
    <th>Library</th>
    <th>1MB message</th>
    <th>1KB message</th>
    <th>32B message</th>
  </tr>
</thead>
<tbody>
  <tr>
    <td>Base-2</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>1.27 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.17 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.47 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>Base-8</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>2.84 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.06 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.18 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="4">Base-16</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>3.67 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.58 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.54 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>165 Mbps &#128315;22.22x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>151 Mbps &#128315;30.4x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>150 Mbps &#128315;23.56x</small></td>
  </tr>
  <tr>
    <td>convert</td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>1.21 Gbps &#128315;3.03x</small></td>
    <td><code>██████████████░░</code> <br> <small>4.05 Gbps &#128315;1.13x</small></td>
    <td><code>██████████████░░</code> <br> <small>3.09 Gbps &#128315;1.14x</small></td>
  </tr>
  <tr>
    <td>hex</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>135 Mbps &#128315;27.18x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>127 Mbps &#128315;36.07x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>125 Mbps &#128315;28.32x</small></td>
  </tr>
  <tr>
    <td rowspan="3">Base-32</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>3.63 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.31 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.2 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>320 Mbps &#128315;11.34x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>253 Mbps &#128315;17.03x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>221 Mbps &#128315;14.48x</small></td>
  </tr>
  <tr>
    <td>base32</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>210 Kbps &#128315;17247.31x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>61.29 Mbps &#128315;70.35x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>63.96 Mbps &#128315;50.08x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-36</td>
    <td>convertlib</td>
    <td></td>
    <td><code>████████████████</code> <br> <small><b>197 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.1 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>BigInt + pointycastle</td>
    <td></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>4.78 Mbps &#128315;41.18x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>17.96 Mbps &#128315;61.21x</small></td>
  </tr>
  <tr>
    <td>Base-45</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>4.28 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>5.21 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-58</td>
    <td>convertlib</td>
    <td></td>
    <td><code>████████████████</code> <br> <small><b>167 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.34 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>2.07 Mbps &#128315;80.65x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>52.32 Mbps &#128315;25.71x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-62</td>
    <td>convertlib</td>
    <td></td>
    <td><code>████████████████</code> <br> <small><b>207 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.24 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>base_x</td>
    <td></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>3.68 Mbps &#128315;56.38x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>47.97 Mbps &#128315;25.86x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-64</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>4.23 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>5.08 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.81 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>█████████████░░░</code> <br> <small>3.39 Gbps &#128315;1.25x</small></td>
    <td><code>█████████████░░░</code> <br> <small>4.02 Gbps &#128315;1.26x</small></td>
    <td><code>████████████░░░░</code> <br> <small>2.87 Gbps &#128315;1.32x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-85</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>4.01 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.82 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.68 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>████████░░░░░░░░</code> <br> <small>1.92 Gbps &#128315;2.09x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>2.44 Gbps &#128315;1.98x</small></td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>1.3 Gbps &#128315;2.83x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Z85</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>4.13 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.84 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.69 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>█████████░░░░░░░</code> <br> <small>2.33 Gbps &#128315;1.78x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>2.65 Gbps &#128315;1.83x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>1.99 Gbps &#128315;1.85x</small></td>
  </tr>
  <tr>
    <td>Bech32</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>1.25 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.35 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.01 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>Punycode</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>792 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>835 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>832 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>IMAP UTF-7</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>1.04 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.14 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.06 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">Percent</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>1.83 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.13 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.49 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:core</td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>445 Mbps &#128315;4.11x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>465 Mbps &#128315;4.58x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>310 Mbps &#128315;4.83x</small></td>
  </tr>
  <tr>
    <td>Quoted-Printable</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>1.34 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.51 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.25 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-8</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>2.56 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.92 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.37 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>████████████░░░░</code> <br> <small>1.87 Gbps &#128315;1.37x</small></td>
    <td><code>███████████░░░░░</code> <br> <small>2.03 Gbps &#128315;1.44x</small></td>
    <td><code>███████████░░░░░</code> <br> <small>1.68 Gbps &#128315;1.41x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-8 (ASCII)</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>6.97 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>7.9 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>7.16 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>████████░░░░░░░░</code> <br> <small>3.55 Gbps &#128315;1.96x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>3.94 Gbps &#128315;2.01x</small></td>
    <td><code>███████░░░░░░░░░</code> <br> <small>3 Gbps &#128315;2.39x</small></td>
  </tr>
  <tr>
    <td>UTF-16</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>2.83 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.01 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.59 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>UTF-32</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>2.17 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.54 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.13 Gbps</b> &#127775;</small></td>
  </tr>
</tbody>
</table>

### Decoding

<table>
<thead>
  <tr>
    <th>Codec</th>
    <th>Library</th>
    <th>1MB message</th>
    <th>1KB message</th>
    <th>32B message</th>
  </tr>
</thead>
<tbody>
  <tr>
    <td>Base-2</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>305 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>971 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.25 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>Base-8</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>3.29 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.6 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.08 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="4">Base-16</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>599 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.37 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.34 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>132 Mbps &#128315;4.53x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>208 Mbps &#128315;6.61x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>211 Mbps &#128315;6.34x</small></td>
  </tr>
  <tr>
    <td>convert</td>
    <td><code>██████████░░░░░░</code> <br> <small>375 Mbps &#128315;1.6x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>700 Mbps &#128315;1.96x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>637 Mbps &#128315;2.1x</small></td>
  </tr>
  <tr>
    <td>hex</td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>132 Mbps &#128315;4.55x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>160 Mbps &#128315;8.56x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>188 Mbps &#128315;7.13x</small></td>
  </tr>
  <tr>
    <td rowspan="3">Base-32</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>3.22 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.27 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.57 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>231 Mbps &#128315;13.93x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>268 Mbps &#128315;12.19x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>290 Mbps &#128315;8.88x</small></td>
  </tr>
  <tr>
    <td>base32</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>100 Mbps &#128315;32.12x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>150 Mbps &#128315;21.88x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>125 Mbps &#128315;20.58x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-36</td>
    <td>convertlib</td>
    <td></td>
    <td><code>████████████████</code> <br> <small><b>409 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.61 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>BigInt + pointycastle</td>
    <td></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>23.89 Mbps &#128315;17.13x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>59.64 Mbps &#128315;27.05x</small></td>
  </tr>
  <tr>
    <td>Base-45</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>3.59 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.73 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.31 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-58</td>
    <td>convertlib</td>
    <td></td>
    <td><code>████████████████</code> <br> <small><b>396 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.79 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>2.35 Mbps &#128315;168.95x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>63.86 Mbps &#128315;27.99x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-62</td>
    <td>convertlib</td>
    <td></td>
    <td><code>████████████████</code> <br> <small><b>406 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.79 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>base_x</td>
    <td></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>5.11 Mbps &#128315;79.44x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>164 Mbps &#128315;10.93x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-64</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>3.46 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.6 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>██████████░░░░░░</code> <br> <small>2.15 Gbps &#128315;1.61x</small></td>
    <td><code>██████████░░░░░░</code> <br> <small>2.19 Gbps &#128315;1.64x</small></td>
    <td><code>██████████░░░░░░</code> <br> <small>1.83 Gbps &#128315;1.64x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-85</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>4.1 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.27 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.18 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>41.69 Mbps &#128315;98.41x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>47.13 Mbps &#128315;90.66x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>40.85 Mbps &#128315;77.73x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Z85</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>4.1 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.29 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.4 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>54.49 Mbps &#128315;75.2x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>54.58 Mbps &#128315;78.6x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>49.96 Mbps &#128315;68.04x</small></td>
  </tr>
  <tr>
    <td>Bech32</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>682 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>864 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>718 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>Punycode</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>582 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>600 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>603 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>IMAP UTF-7</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>533 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>538 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>438 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">Percent</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>1.52 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.59 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.31 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:core</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>219 Mbps &#128315;6.94x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>443 Mbps &#128315;3.58x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>396 Mbps &#128315;3.3x</small></td>
  </tr>
  <tr>
    <td>Quoted-Printable</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>2.04 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.14 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.62 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-8</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small>1.17 Gbps</small></td>
    <td><code>████████████████</code> <br> <small>1.23 Gbps</small></td>
    <td><code>███████████░░░░░</code> <br> <small>781 Mbps</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>████████████████</code> <br> <small><b>1.2 Gbps</b> &#128314;1.02x</small></td>
    <td><code>████████████████</code> <br> <small><b>1.27 Gbps</b> &#128314;1.03x</small></td>
    <td><code>████████████████</code> <br> <small><b>1.17 Gbps</b> &#128314;1.5x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-8 (ASCII)</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>31.03 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>95.68 Gbps</b> &#127775;</small></td>
    <td><code>████████████░░░░</code> <br> <small>8.41 Gbps</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>████████████████</code> <br> <small>30.81 Gbps &#128315;1.01x</small></td>
    <td><code>█████████████░░░</code> <br> <small>79.49 Gbps &#128315;1.2x</small></td>
    <td><code>████████████████</code> <br> <small><b>11 Gbps</b> &#128314;1.31x</small></td>
  </tr>
  <tr>
    <td>UTF-16</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>638 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>657 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>503 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>UTF-32</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>522 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>534 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>429 Mbps</b> &#127775;</small></td>
  </tr>
</tbody>
</table>

> **Warning:** "Base-16 / base_codecs" varied by ±15% between batches in "1KB message": the machine was busy. Close other programs and run again.

### BigInt

<table>
<thead>
  <tr>
    <th>Codec</th>
    <th>Library</th>
    <th>4KB message</th>
    <th>256B message</th>
    <th>32B message</th>
  </tr>
</thead>
<tbody>
  <tr>
    <td rowspan="3">bytes → BigInt</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>479 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>542 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>643 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>hex + BigInt.parse</td>
    <td><code>███████░░░░░░░░░</code> <br> <small>200 Mbps &#128315;2.39x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>184 Mbps &#128315;2.95x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>95.21 Mbps &#128315;6.76x</small></td>
  </tr>
  <tr>
    <td>pointycastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>12.51 Mbps &#128315;38.3x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>104 Mbps &#128315;5.19x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>184 Mbps &#128315;3.5x</small></td>
  </tr>
  <tr>
    <td rowspan="3">BigInt → bytes</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>863 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>989 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.03 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>toRadixString + fromHex</td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>145 Mbps &#128315;5.96x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>143 Mbps &#128315;6.9x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>132 Mbps &#128315;7.78x</small></td>
  </tr>
  <tr>
    <td>pointycastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>38.92 Mbps &#128315;22.18x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>219 Mbps &#128315;4.52x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>288 Mbps &#128315;3.57x</small></td>
  </tr>
</tbody>
</table>

### Crypt

<table>
<thead>
  <tr>
    <th>Codec</th>
    <th>Library</th>
    <th>argon2id (96 chars)</th>
    <th>bcrypt (60 chars)</th>
  </tr>
</thead>
<tbody>
  <tr>
    <td>fromCrypt</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>1.01 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.45 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>toCrypt</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>671 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.16 Gbps</b> &#127775;</small></td>
  </tr>
</tbody>
</table>

> All benchmarks are done on _AMD Ryzen 7 5800X_ CPU + _3200MHz_ RAM using compiled _exe_
>
> Dart SDK version: 3.14.0 (stable) (Wed Nov 4 16:28:39 2026 -0800) on "windows_x64"
