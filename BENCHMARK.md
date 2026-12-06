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
    <td><code>████████████████</code> <br> <small><b>1.15 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.44 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>Base-8</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>2.78 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.04 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.18 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="4">Base-16</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>3.29 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.04 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.23 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>172 Mbps &#128315;19.07x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>159 Mbps &#128315;25.35x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>156 Mbps &#128315;20.69x</small></td>
  </tr>
  <tr>
    <td>convert</td>
    <td><code>███████████████░</code> <br> <small>3.14 Gbps &#128315;1.05x</small></td>
    <td><code>████████████████</code> <br> <small>4.03 Gbps</small></td>
    <td><code>███████████████░</code> <br> <small>3.1 Gbps &#128315;1.04x</small></td>
  </tr>
  <tr>
    <td>hex</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>140 Mbps &#128315;23.49x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>132 Mbps &#128315;30.67x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>128 Mbps &#128315;25.22x</small></td>
  </tr>
  <tr>
    <td rowspan="3">Base-32</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>3.59 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.31 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.19 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>317 Mbps &#128315;11.32x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>250 Mbps &#128315;17.22x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>219 Mbps &#128315;14.57x</small></td>
  </tr>
  <tr>
    <td>base32</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>223 Kbps &#128315;16105.99x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>53.42 Mbps &#128315;80.73x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>54.91 Mbps &#128315;58.18x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-36</td>
    <td>convertlib</td>
    <td></td>
    <td><code>████████████████</code> <br> <small><b>195 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.13 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>BigInt</td>
    <td></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>5.65 Mbps &#128315;34.54x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>20.38 Mbps &#128315;55.42x</small></td>
  </tr>
  <tr>
    <td>Base-45</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>4.21 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>5.21 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.01 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-58</td>
    <td>convertlib</td>
    <td></td>
    <td><code>████████████████</code> <br> <small><b>164 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.37 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>2.16 Mbps &#128315;75.93x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>53.28 Mbps &#128315;25.64x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-62</td>
    <td>convertlib</td>
    <td></td>
    <td><code>████████████████</code> <br> <small><b>205 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.21 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>base_x</td>
    <td></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>3.63 Mbps &#128315;56.64x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>41.06 Mbps &#128315;29.35x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-64</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>4.12 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>5.08 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.77 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>█████████████░░░</code> <br> <small>3.28 Gbps &#128315;1.26x</small></td>
    <td><code>████████████░░░░</code> <br> <small>3.89 Gbps &#128315;1.31x</small></td>
    <td><code>████████████░░░░</code> <br> <small>2.81 Gbps &#128315;1.34x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-85</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>3.9 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.72 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.62 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>████████░░░░░░░░</code> <br> <small>1.92 Gbps &#128315;2.03x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>2.43 Gbps &#128315;1.94x</small></td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>1.3 Gbps &#128315;2.78x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Z85</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>4 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.8 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.67 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>█████████░░░░░░░</code> <br> <small>2.28 Gbps &#128315;1.75x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>2.64 Gbps &#128315;1.82x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>2.01 Gbps &#128315;1.83x</small></td>
  </tr>
  <tr>
    <td>Bech32</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>1.23 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.32 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>976 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>Punycode</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>745 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>781 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>783 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>IMAP UTF-7</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>1.06 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.17 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.08 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">Percent</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>1.87 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.13 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.58 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:core</td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>429 Mbps &#128315;4.35x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>442 Mbps &#128315;4.81x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>292 Mbps &#128315;5.4x</small></td>
  </tr>
  <tr>
    <td>Quoted-Printable</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>1.38 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.6 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.24 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-8</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>2.53 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.93 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.47 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>████████████░░░░</code> <br> <small>1.86 Gbps &#128315;1.36x</small></td>
    <td><code>███████████░░░░░</code> <br> <small>2.03 Gbps &#128315;1.44x</small></td>
    <td><code>███████████░░░░░</code> <br> <small>1.68 Gbps &#128315;1.47x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-8 (ASCII)</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>7.1 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>7.86 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>7.14 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>████████░░░░░░░░</code> <br> <small>3.62 Gbps &#128315;1.96x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>3.93 Gbps &#128315;2x</small></td>
    <td><code>███████░░░░░░░░░</code> <br> <small>3.02 Gbps &#128315;2.36x</small></td>
  </tr>
  <tr>
    <td>UTF-16</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>2.7 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.87 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.49 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>UTF-32</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>2.43 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.96 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.42 Gbps</b> &#127775;</small></td>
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
    <td><code>████████████████</code> <br> <small><b>1.26 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.31 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.25 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>Base-8</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>3.26 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.59 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.07 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="4">Base-16</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>1.55 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.68 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.5 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>198 Mbps &#128315;7.82x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>200 Mbps &#128315;8.4x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>191 Mbps &#128315;7.84x</small></td>
  </tr>
  <tr>
    <td>convert</td>
    <td><code>███████░░░░░░░░░</code> <br> <small>687 Mbps &#128315;2.25x</small></td>
    <td><code>███████░░░░░░░░░</code> <br> <small>699 Mbps &#128315;2.41x</small></td>
    <td><code>███████░░░░░░░░░</code> <br> <small>644 Mbps &#128315;2.33x</small></td>
  </tr>
  <tr>
    <td>hex</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>194 Mbps &#128315;7.96x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>161 Mbps &#128315;10.48x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>151 Mbps &#128315;9.96x</small></td>
  </tr>
  <tr>
    <td rowspan="3">Base-32</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>3.1 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.15 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.53 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>262 Mbps &#128315;11.82x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>195 Mbps &#128315;16.13x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>218 Mbps &#128315;11.61x</small></td>
  </tr>
  <tr>
    <td>base32</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>75.66 Mbps &#128315;40.93x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>152 Mbps &#128315;20.75x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>117 Mbps &#128315;21.6x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-36</td>
    <td>convertlib</td>
    <td></td>
    <td><code>████████████████</code> <br> <small><b>410 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.67 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>BigInt</td>
    <td></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>32.56 Mbps &#128315;12.58x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>67.88 Mbps &#128315;24.66x</small></td>
  </tr>
  <tr>
    <td>Base-45</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>3.57 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.72 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.31 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-58</td>
    <td>convertlib</td>
    <td></td>
    <td><code>████████████████</code> <br> <small><b>397 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.8 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>2.34 Mbps &#128315;169.33x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>63.97 Mbps &#128315;28.16x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-62</td>
    <td>convertlib</td>
    <td></td>
    <td><code>████████████████</code> <br> <small><b>407 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.81 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>base_x</td>
    <td></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>5.14 Mbps &#128315;79.2x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>163 Mbps &#128315;11.06x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-64</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>3.61 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.73 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.08 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>██████████░░░░░░</code> <br> <small>2.21 Gbps &#128315;1.63x</small></td>
    <td><code>██████████░░░░░░</code> <br> <small>2.24 Gbps &#128315;1.67x</small></td>
    <td><code>██████████░░░░░░</code> <br> <small>1.86 Gbps &#128315;1.66x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-85</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>4.33 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.59 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.37 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>40.41 Mbps &#128315;107.26x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>47.52 Mbps &#128315;96.69x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>40.65 Mbps &#128315;83.01x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Z85</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>4.4 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.6 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.61 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>53.65 Mbps &#128315;81.94x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>54.33 Mbps &#128315;84.65x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>51.57 Mbps &#128315;69.94x</small></td>
  </tr>
  <tr>
    <td>Bech32</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>864 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>879 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>667 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>Punycode</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>615 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>619 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>631 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>IMAP UTF-7</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>522 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>534 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>440 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">Percent</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>1.54 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.62 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.34 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:core</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>132 Mbps &#128315;11.7x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>468 Mbps &#128315;3.46x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>398 Mbps &#128315;3.38x</small></td>
  </tr>
  <tr>
    <td>Quoted-Printable</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>2.01 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.13 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.67 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-8</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>1.36 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.42 Gbps</b> &#127775;</small></td>
    <td><code>████████████░░░░</code> <br> <small>914 Mbps</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>██████████████░░</code> <br> <small>1.21 Gbps &#128315;1.13x</small></td>
    <td><code>███████████████░</code> <br> <small>1.33 Gbps &#128315;1.07x</small></td>
    <td><code>████████████████</code> <br> <small><b>1.21 Gbps</b> &#128314;1.32x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-8 (ASCII)</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>29.91 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small>83.35 Gbps</small></td>
    <td><code>██████████░░░░░░</code> <br> <small>7.05 Gbps</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>███████████████░</code> <br> <small>28.7 Gbps &#128315;1.04x</small></td>
    <td><code>████████████████</code> <br> <small><b>84.3 Gbps</b> &#128314;1.01x</small></td>
    <td><code>████████████████</code> <br> <small><b>11.28 Gbps</b> &#128314;1.6x</small></td>
  </tr>
  <tr>
    <td>UTF-16</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>649 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>683 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>503 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>UTF-32</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>551 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>567 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>462 Mbps</b> &#127775;</small></td>
  </tr>
</tbody>
</table>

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
    <td><code>████████████████</code> <br> <small><b>497 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>565 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>657 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>hex + BigInt.parse</td>
    <td><code>███████░░░░░░░░░</code> <br> <small>209 Mbps &#128315;2.38x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>182 Mbps &#128315;3.1x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>93.93 Mbps &#128315;6.99x</small></td>
  </tr>
  <tr>
    <td>pointycastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>12.35 Mbps &#128315;40.21x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>106 Mbps &#128315;5.34x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>188 Mbps &#128315;3.49x</small></td>
  </tr>
  <tr>
    <td rowspan="3">BigInt → bytes</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>923 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.06 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.08 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>toRadixString + fromHex</td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>145 Mbps &#128315;6.38x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>143 Mbps &#128315;7.42x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>131 Mbps &#128315;8.27x</small></td>
  </tr>
  <tr>
    <td>pointycastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>39.35 Mbps &#128315;23.47x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>224 Mbps &#128315;4.74x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>309 Mbps &#128315;3.5x</small></td>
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
    <td><code>████████████████</code> <br> <small><b>997 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.34 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>toCrypt</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>572 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.05 Gbps</b> &#127775;</small></td>
  </tr>
</tbody>
</table>

> All benchmarks are done on _AMD Ryzen 7 5800X_ CPU + _3200MHz_ RAM using compiled _exe_
>
> Dart SDK version: 3.14.0 (stable) (Wed Nov 4 16:28:39 2026 -0800) on "windows_x64"
