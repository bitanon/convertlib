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
    <td><code>████████████████</code> <br> <small><b>1.42 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>Base-8</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>2.97 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.04 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.05 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="4">Base-16</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>3.83 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.58 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.53 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>173 Mbps &#128315;22.14x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>160 Mbps &#128315;28.59x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>154 Mbps &#128315;22.92x</small></td>
  </tr>
  <tr>
    <td>convert</td>
    <td><code>██████████████░░</code> <br> <small>3.3 Gbps &#128315;1.16x</small></td>
    <td><code>██████████████░░</code> <br> <small>4.03 Gbps &#128315;1.14x</small></td>
    <td><code>██████████████░░</code> <br> <small>3.08 Gbps &#128315;1.15x</small></td>
  </tr>
  <tr>
    <td>hex</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>136 Mbps &#128315;28.16x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>128 Mbps &#128315;35.84x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>125 Mbps &#128315;28.24x</small></td>
  </tr>
  <tr>
    <td rowspan="3">Base-32</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>3.7 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.38 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.24 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>307 Mbps &#128315;12.05x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>254 Mbps &#128315;17.24x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>224 Mbps &#128315;14.46x</small></td>
  </tr>
  <tr>
    <td>base32</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>244 Kbps &#128315;15163.93x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>58.5 Mbps &#128315;74.87x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>59.98 Mbps &#128315;54.02x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-36</td>
    <td>convertlib</td>
    <td></td>
    <td><code>████████████████</code> <br> <small><b>199 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.12 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>BigInt</td>
    <td></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>5.59 Mbps &#128315;35.6x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>20.13 Mbps &#128315;55.64x</small></td>
  </tr>
  <tr>
    <td>Base-45</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>4.39 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>5.18 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.97 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-58</td>
    <td>convertlib</td>
    <td></td>
    <td><code>████████████████</code> <br> <small><b>164 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.35 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>2.07 Mbps &#128315;79.23x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>51.53 Mbps &#128315;26.18x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-62</td>
    <td>convertlib</td>
    <td></td>
    <td><code>████████████████</code> <br> <small><b>210 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.22 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>base_x</td>
    <td></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>3.55 Mbps &#128315;59.02x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>46.13 Mbps &#128315;26.38x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-64</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>4.35 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>5.04 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.75 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>████████████░░░░</code> <br> <small>3.33 Gbps &#128315;1.31x</small></td>
    <td><code>████████████░░░░</code> <br> <small>3.72 Gbps &#128315;1.36x</small></td>
    <td><code>████████████░░░░</code> <br> <small>2.72 Gbps &#128315;1.38x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-85</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>4.03 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.6 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.57 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>████████░░░░░░░░</code> <br> <small>1.98 Gbps &#128315;2.04x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>2.38 Gbps &#128315;1.93x</small></td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>1.29 Gbps &#128315;2.76x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Z85</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>3.99 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.56 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.58 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>█████████░░░░░░░</code> <br> <small>2.29 Gbps &#128315;1.74x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>2.58 Gbps &#128315;1.77x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>1.96 Gbps &#128315;1.83x</small></td>
  </tr>
  <tr>
    <td>Bech32</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>1.21 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.3 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>953 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>Punycode</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>751 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>782 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>777 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>IMAP UTF-7</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>1.06 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.15 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.08 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">Percent</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>1.87 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.19 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.64 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:core</td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>486 Mbps &#128315;3.84x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>512 Mbps &#128315;4.27x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>340 Mbps &#128315;4.82x</small></td>
  </tr>
  <tr>
    <td>Quoted-Printable</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>1.32 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.52 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.2 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-8</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>2.57 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.82 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.3 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>███████████░░░░░</code> <br> <small>1.82 Gbps &#128315;1.41x</small></td>
    <td><code>███████████░░░░░</code> <br> <small>1.95 Gbps &#128315;1.45x</small></td>
    <td><code>███████████░░░░░</code> <br> <small>1.63 Gbps &#128315;1.41x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-8 (ASCII)</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>7.34 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>7.86 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>7.03 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>████████░░░░░░░░</code> <br> <small>3.72 Gbps &#128315;1.97x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>3.91 Gbps &#128315;2.01x</small></td>
    <td><code>███████░░░░░░░░░</code> <br> <small>2.97 Gbps &#128315;2.37x</small></td>
  </tr>
  <tr>
    <td>UTF-16</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>2.47 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.7 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.18 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>UTF-32</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>2.25 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.67 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.18 Gbps</b> &#127775;</small></td>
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
    <td><code>████████████████</code> <br> <small><b>3.28 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.59 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.06 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="4">Base-16</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>1.69 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.86 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.63 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>160 Mbps &#128315;10.56x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>164 Mbps &#128315;11.34x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>158 Mbps &#128315;10.32x</small></td>
  </tr>
  <tr>
    <td>convert</td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>682 Mbps &#128315;2.48x</small></td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>692 Mbps &#128315;2.69x</small></td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>636 Mbps &#128315;2.56x</small></td>
  </tr>
  <tr>
    <td>hex</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>159 Mbps &#128315;10.63x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>162 Mbps &#128315;11.48x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>149 Mbps &#128315;10.94x</small></td>
  </tr>
  <tr>
    <td rowspan="3">Base-32</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>3.09 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.16 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.57 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>203 Mbps &#128315;15.23x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>204 Mbps &#128315;15.49x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>182 Mbps &#128315;14.15x</small></td>
  </tr>
  <tr>
    <td>base32</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>104 Mbps &#128315;29.63x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>152 Mbps &#128315;20.79x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>119 Mbps &#128315;21.68x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-36</td>
    <td>convertlib</td>
    <td></td>
    <td><code>████████████████</code> <br> <small><b>409 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.7 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>BigInt</td>
    <td></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>27.14 Mbps &#128315;15.07x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>47.25 Mbps &#128315;35.87x</small></td>
  </tr>
  <tr>
    <td>Base-45</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>3.63 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.73 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.29 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-58</td>
    <td>convertlib</td>
    <td></td>
    <td><code>████████████████</code> <br> <small><b>397 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.84 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>2.34 Mbps &#128315;169.54x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>63.08 Mbps &#128315;29.17x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-62</td>
    <td>convertlib</td>
    <td></td>
    <td><code>████████████████</code> <br> <small><b>407 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.84 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>base_x</td>
    <td></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>5.11 Mbps &#128315;79.62x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>161 Mbps &#128315;11.43x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-64</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>3.61 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.72 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.05 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>██████████░░░░░░</code> <br> <small>2.21 Gbps &#128315;1.63x</small></td>
    <td><code>██████████░░░░░░</code> <br> <small>2.24 Gbps &#128315;1.66x</small></td>
    <td><code>██████████░░░░░░</code> <br> <small>1.82 Gbps &#128315;1.68x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-85</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>4.45 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.58 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.33 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>41.14 Mbps &#128315;108.17x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>47.28 Mbps &#128315;96.87x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>40.9 Mbps &#128315;81.45x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Z85</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>4.45 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.59 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.55 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>51.53 Mbps &#128315;86.36x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>51.28 Mbps &#128315;89.51x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>47.3 Mbps &#128315;75.08x</small></td>
  </tr>
  <tr>
    <td>Bech32</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>834 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>878 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>683 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>Punycode</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>612 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>629 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>610 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>IMAP UTF-7</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>511 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>531 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>457 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">Percent</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>1.62 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.68 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.37 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:core</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>213 Mbps &#128315;7.61x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>442 Mbps &#128315;3.8x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>395 Mbps &#128315;3.47x</small></td>
  </tr>
  <tr>
    <td>Quoted-Printable</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>2.06 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.12 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.68 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-8</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>1.21 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.29 Gbps</b> &#127775;</small></td>
    <td><code>████████████░░░░</code> <br> <small>843 Mbps </small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>████████████████</code> <br> <small>1.21 Gbps &#128315;1x</small></td>
    <td><code>███████████████░</code> <br> <small>1.24 Gbps &#128315;1.04x</small></td>
    <td><code>████████████████</code> <br> <small><b>1.13 Gbps</b> &#128314;1.34x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-8 (ASCII)</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small>28.6 Gbps </small></td>
    <td><code>███████████████░</code> <br> <small>76.68 Gbps </small></td>
    <td><code>██████████████░░</code> <br> <small>9.51 Gbps </small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>████████████████</code> <br> <small><b>28.74 Gbps</b> &#128314;1x</small></td>
    <td><code>████████████████</code> <br> <small><b>81.86 Gbps</b> &#128314;1.07x</small></td>
    <td><code>████████████████</code> <br> <small><b>10.71 Gbps</b> &#128314;1.13x</small></td>
  </tr>
  <tr>
    <td>UTF-16</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>705 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>727 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>562 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>UTF-32</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>587 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>606 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>498 Mbps</b> &#127775;</small></td>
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
    <td><code>████████████████</code> <br> <small><b>504 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>583 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>692 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>hex + BigInt.parse</td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>187 Mbps &#128315;2.7x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>182 Mbps &#128315;3.2x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>93.45 Mbps &#128315;7.4x</small></td>
  </tr>
  <tr>
    <td>pointycastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>12.42 Mbps &#128315;40.57x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>102 Mbps &#128315;5.72x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>188 Mbps &#128315;3.68x</small></td>
  </tr>
  <tr>
    <td rowspan="3">BigInt → bytes</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>818 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>957 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>991 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>toRadixString + fromHex</td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>147 Mbps &#128315;5.56x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>145 Mbps &#128315;6.6x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>130 Mbps &#128315;7.62x</small></td>
  </tr>
  <tr>
    <td>pointycastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>32.95 Mbps &#128315;24.81x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>192 Mbps &#128315;4.98x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>273 Mbps &#128315;3.63x</small></td>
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
    <td><code>████████████████</code> <br> <small><b>1.43 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>toCrypt</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>655 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.06 Gbps</b> &#127775;</small></td>
  </tr>
</tbody>
</table>

> All benchmarks are done on _AMD Ryzen 7 5800X_ CPU + _3200MHz_ RAM using compiled _exe_
>
> Dart SDK version: 3.14.0 (stable) (Wed Nov 4 16:28:39 2026 -0800) on "windows_x64"
