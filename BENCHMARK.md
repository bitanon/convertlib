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
> Base-36, Base-58 and Base-62 are quadratic in the input size, so their payload is capped at 1KB.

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
    <td><code>████████████████</code> <br> <small><b>1.23 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.13 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.42 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>Base-8</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>2.88 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.98 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.14 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="4">Base-16</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>3.5 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.24 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.39 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>169 Mbps &#128315;20.69x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>156 Mbps &#128315;27.13x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>153 Mbps &#128315;22.16x</small></td>
  </tr>
  <tr>
    <td>convert</td>
    <td><code>███████████████░</code> <br> <small>3.35 Gbps &#128315;1.05x</small></td>
    <td><code>███████████████░</code> <br> <small>3.98 Gbps &#128315;1.06x</small></td>
    <td><code>███████████████░</code> <br> <small>3.09 Gbps &#128315;1.09x</small></td>
  </tr>
  <tr>
    <td>hex</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>140 Mbps &#128315;25.08x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>130 Mbps &#128315;32.69x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>128 Mbps &#128315;26.54x</small></td>
  </tr>
  <tr>
    <td rowspan="3">Base-32</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>3.66 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.26 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.22 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>305 Mbps &#128315;11.99x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>250 Mbps &#128315;17.07x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>219 Mbps &#128315;14.67x</small></td>
  </tr>
  <tr>
    <td>base32</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>244 Kbps &#128315;14965.61x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>60.23 Mbps &#128315;70.74x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>63.16 Mbps &#128315;50.96x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-36</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>201 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>201 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.13 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>BigInt</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>5.62 Mbps &#128315;35.74x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>5.62 Mbps &#128315;35.7x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>20.59 Mbps &#128315;54.8x</small></td>
  </tr>
  <tr>
    <td>Base-45</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>4.15 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.83 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.77 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-58</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>164 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>164 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.31 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>2.39 Mbps &#128315;68.7x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>2.39 Mbps &#128315;68.82x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>54.77 Mbps &#128315;23.86x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-62</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>213 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>211 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.23 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>base_x</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>3.68 Mbps &#128315;57.89x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>3.68 Mbps &#128315;57.48x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>47.83 Mbps &#128315;25.76x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-64</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>4.33 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>5.02 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.81 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>█████████████░░░</code> <br> <small>3.5 Gbps &#128315;1.24x</small></td>
    <td><code>█████████████░░░</code> <br> <small>3.98 Gbps &#128315;1.26x</small></td>
    <td><code>████████████░░░░</code> <br> <small>2.87 Gbps &#128315;1.33x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-85</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>4.11 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.68 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.64 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>████████░░░░░░░░</code> <br> <small>2.02 Gbps &#128315;2.03x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>2.41 Gbps &#128315;1.95x</small></td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>1.26 Gbps &#128315;2.9x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Z85</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>4.02 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.62 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.62 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>█████████░░░░░░░</code> <br> <small>2.35 Gbps &#128315;1.71x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>2.62 Gbps &#128315;1.76x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>2 Gbps &#128315;1.81x</small></td>
  </tr>
  <tr>
    <td>Bech32</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>1.27 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.35 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>987 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>Punycode</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>773 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>818 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>812 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">Percent</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>1.87 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.16 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.65 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:core</td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>470 Mbps &#128315;3.98x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>496 Mbps &#128315;4.36x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>339 Mbps &#128315;4.88x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-8</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>2.66 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.91 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.38 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>███████████░░░░░</code> <br> <small>1.86 Gbps &#128315;1.43x</small></td>
    <td><code>███████████░░░░░</code> <br> <small>1.97 Gbps &#128315;1.48x</small></td>
    <td><code>███████████░░░░░</code> <br> <small>1.65 Gbps &#128315;1.44x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-8 (ASCII)</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>7.36 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>7.82 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>7.03 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>████████░░░░░░░░</code> <br> <small>3.77 Gbps &#128315;1.95x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>3.87 Gbps &#128315;2.02x</small></td>
    <td><code>███████░░░░░░░░░</code> <br> <small>3.01 Gbps &#128315;2.33x</small></td>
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
    <td><code>████████████████</code> <br> <small><b>1.27 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.3 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.24 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>Base-8</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>3.29 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.57 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.06 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="4">Base-16</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>1.55 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.84 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.53 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>164 Mbps &#128315;9.45x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>165 Mbps &#128315;11.17x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>162 Mbps &#128315;9.46x</small></td>
  </tr>
  <tr>
    <td>convert</td>
    <td><code>███████░░░░░░░░░</code> <br> <small>658 Mbps &#128315;2.35x</small></td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>687 Mbps &#128315;2.68x</small></td>
    <td><code>███████░░░░░░░░░</code> <br> <small>622 Mbps &#128315;2.46x</small></td>
  </tr>
  <tr>
    <td>hex</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>155 Mbps &#128315;9.98x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>159 Mbps &#128315;11.59x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>148 Mbps &#128315;10.31x</small></td>
  </tr>
  <tr>
    <td rowspan="3">Base-32</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>3.16 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.21 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.61 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>188 Mbps &#128315;16.82x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>177 Mbps &#128315;18.08x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>183 Mbps &#128315;14.27x</small></td>
  </tr>
  <tr>
    <td>base32</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>100 Mbps &#128315;31.52x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>150 Mbps &#128315;21.36x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>118 Mbps &#128315;22.12x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-36</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>408 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>408 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.65 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>BigInt</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>27.05 Mbps &#128315;15.09x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>27.12 Mbps &#128315;15.05x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>46.99 Mbps &#128315;35.19x</small></td>
  </tr>
  <tr>
    <td>Base-45</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>3.47 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.52 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.14 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-58</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>396 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>396 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.79 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>2.34 Mbps &#128315;169.21x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>2.34 Mbps &#128315;169.15x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>63.61 Mbps &#128315;28.22x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-62</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>406 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>406 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.64 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>base_x</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>5.12 Mbps &#128315;79.24x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>5.12 Mbps &#128315;79.22x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>166 Mbps &#128315;9.92x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-64</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>3.76 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.83 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.13 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>█████████░░░░░░░</code> <br> <small>2.21 Gbps &#128315;1.7x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>2.23 Gbps &#128315;1.72x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>1.81 Gbps &#128315;1.73x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Base-85</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>4.2 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.26 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.22 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>41.18 Mbps &#128315;102.1x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>46.58 Mbps &#128315;91.49x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>40.55 Mbps &#128315;79.46x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Z85</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>4.2 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.27 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.43 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>base_codecs</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>50.99 Mbps &#128315;82.43x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>52.13 Mbps &#128315;81.97x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>46.71 Mbps &#128315;73.36x</small></td>
  </tr>
  <tr>
    <td>Bech32</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>906 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>914 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>710 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>Punycode</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>623 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>633 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>667 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">Percent</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>1.55 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.64 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.34 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>dart:core</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>218 Mbps &#128315;7.14x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>439 Mbps &#128315;3.74x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>396 Mbps &#128315;3.39x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-8</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>1.34 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.41 Gbps</b> &#127775;</small></td>
    <td><code>████████████░░░░</code> <br> <small>923 Mbps </small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>█████████████░░░</code> <br> <small>1.12 Gbps &#128315;1.2x</small></td>
    <td><code>███████████████░</code> <br> <small>1.32 Gbps &#128315;1.06x</small></td>
    <td><code>████████████████</code> <br> <small><b>1.21 Gbps</b> &#128314;1.31x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UTF-8 (ASCII)</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small>35.31 Gbps </small></td>
    <td><code>████████████████</code> <br> <small><b>82.4 Gbps</b> &#127775;</small></td>
    <td><code>████████████░░░░</code> <br> <small>8.8 Gbps </small></td>
  </tr>
  <tr>
    <td>dart:convert</td>
    <td><code>████████████████</code> <br> <small><b>35.57 Gbps</b> &#128314;1.01x</small></td>
    <td><code>███████████████░</code> <br> <small>78.09 Gbps &#128315;1.06x</small></td>
    <td><code>████████████████</code> <br> <small><b>11.3 Gbps</b> &#128314;1.28x</small></td>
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
    <td><code>████████████████</code> <br> <small><b>494 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>568 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>660 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>hex + BigInt.parse</td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>200 Mbps &#128315;2.48x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>183 Mbps &#128315;3.1x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>93.96 Mbps &#128315;7.02x</small></td>
  </tr>
  <tr>
    <td>pointycastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>12.42 Mbps &#128315;39.82x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>101 Mbps &#128315;5.63x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>193 Mbps &#128315;3.42x</small></td>
  </tr>
  <tr>
    <td rowspan="3">BigInt → bytes</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>139 Mbps</b> &#127775;</small></td>
    <td><code>██████████░░░░░░</code> <br> <small>137 Mbps </small></td>
    <td><code>███████░░░░░░░░░</code> <br> <small>126 Mbps </small></td>
  </tr>
  <tr>
    <td>toRadixString + fromHex</td>
    <td><code>████████████████</code> <br> <small>139 Mbps &#128315;1x</small></td>
    <td><code>██████████░░░░░░</code> <br> <small>136 Mbps &#128315;1x</small></td>
    <td><code>███████░░░░░░░░░</code> <br> <small>125 Mbps &#128315;1.01x</small></td>
  </tr>
  <tr>
    <td>pointycastle</td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>38.61 Mbps &#128315;3.61x</small></td>
    <td><code>████████████████</code> <br> <small><b>224 Mbps</b> &#128314;1.64x</small></td>
    <td><code>████████████████</code> <br> <small><b>293 Mbps</b> &#128314;2.33x</small></td>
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
    <td><code>████████████████</code> <br> <small><b>999 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.39 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>toCrypt</td>
    <td>convertlib</td>
    <td><code>████████████████</code> <br> <small><b>660 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.12 Gbps</b> &#127775;</small></td>
  </tr>
</tbody>
</table>

> All benchmarks are done on _AMD Ryzen 7 5800X_ CPU + _3200MHz_ RAM using compiled _exe_
>
> Dart SDK version: 3.14.0 (stable) (Wed Nov 4 16:28:39 2026 -0800) on "windows_x64"
