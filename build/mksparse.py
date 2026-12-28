#!/usr/bin/env python3
"""ext4 image -> Android sparse image: mksparse.py IN.img OUT.img

img2simg stores zero blocks as "fill" chunks, and on xun the old contents of
userdata survived there. Here every block the filesystem uses is written as
raw data, zeros included; only free blocks are skipped."""
import re
import struct
import subprocess
import sys

src, dst = sys.argv[1:3]
dump = subprocess.run(["dumpe2fs", src], check=True, capture_output=True,
                      text=True, env={"LC_ALL": "C", "PATH": "/usr/sbin:/sbin:/usr/bin:/bin"}).stdout
total = int(re.search(r"^Block count:\s+(\d+)", dump, re.M).group(1))
bs = int(re.search(r"^Block size:\s+(\d+)", dump, re.M).group(1))

free = []
for line in re.findall(r"^  Free blocks: (.*)$", dump, re.M):
    for part in filter(None, line.split(", ")):
        a, _, b = part.partition("-")
        free.append((int(a), int(b or a) + 1))
assert free, "no free block list in dumpe2fs output"

chunks, pos = [], 0  # (is_raw, first block, block count)
for a, b in sorted(free) + [(total, total)]:
    while pos < a:  # used blocks, at most 64 MiB per chunk
        n = min(a - pos, (64 << 20) // bs)
        chunks.append((True, pos, n))
        pos += n
    if b > a:
        chunks.append((False, a, b - a))
        pos = b

with open(src, "rb") as f, open(dst, "wb") as out:
    out.write(struct.pack("<IHHHHIIII", 0xED26FF3A, 1, 0, 28, 12, bs, total,
                          len(chunks), 0))
    for raw, start, n in chunks:
        out.write(struct.pack("<HHII", 0xCAC1 if raw else 0xCAC3, 0, n,
                              12 + (n * bs if raw else 0)))
        if raw:
            f.seek(start * bs)
            data = f.read(n * bs)
            assert len(data) == n * bs
            out.write(data)
print(f"{dst}: {sum(n for r, _, n in chunks if r) * bs >> 20} MiB of raw data")
