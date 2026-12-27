# Bundled fonts

Every bundled font declares **SIL Open Font License 1.1** in its own embedded font `name` table. Each font has its own official licence file in `licenses/`. Sources below are taken directly from each font's embedded copyright notice (no guesses).

| File | Family | Copyright / project source | License |
|---|---|---|---|
| `BigShoulders.ttf` | Big Shoulders | Copyright 2019 The Big Shoulders Project Authors (https://github.com/xotypeco/big_shoulders) | SIL OFL-1.1 |
| `DotGothic16-Regular.ttf` | DotGothic16 | Copyright 2020 The DotGothic16 Project Authors (https://github.com/fontworks-fonts/DotGothic16/) | SIL OFL-1.1 |
| `Michroma-Regular.ttf` | Michroma | Copyright 2011 The Michroma Project Authors (https://github.com/googlefonts/Michroma-font) | SIL OFL-1.1 |
| `ShipporiMincho-Medium.ttf` | Shippori Mincho | Copyright 2021 The Shippori Mincho Project Authors (https://github.com/fontdasu/ShipporiMincho) | SIL OFL-1.1 |
| `Unbounded.ttf` | Unbounded | Copyright 2022 The Unbounded Project Authors (https://github.com/googlefonts/unbounded) | SIL OFL-1.1 |
| `YoungSerif-Regular.ttf` | Young Serif | Copyright 2023 The Young Serif Project Authors (https://github.com/noirblancrouge/YoungSerif) | SIL OFL-1.1 |
| `ZenMaruGothic-Medium.ttf` | Zen Maru Gothic | Copyright 2021 The Zen Maru Gothic Authors (https://github.com/googlefonts/zen-marugothic) | SIL OFL-1.1 |

To re-check the embedded license metadata of any font:

```bash
python3 - <<'PY'
import struct, sys
d = open(sys.argv[1], 'rb').read()
num = struct.unpack('>H', d[4:6])[0]
for i in range(num):
    tag, cs, off, ln = struct.unpack('>4sIII', d[12 + 16*i:28 + 16*i])
    if tag == b'name': break
fmt, count, stroff = struct.unpack('>HHH', d[off:off+6])
for j in range(count):
    pid, eid, lid, nid, length, offset = struct.unpack('>HHHHHH', d[off+6+12*j:off+18+12*j])
    if nid in (0, 13) and pid == 3:
        print(nid, d[off+stroff+offset:off+stroff+offset+length].decode('utf-16-be', 'replace'))
PY path/to/font.ttf
```
