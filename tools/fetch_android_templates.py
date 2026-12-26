#!/usr/bin/env python3
"""
Downloads ONLY Android export templates from Godot's 1.35 GB .tpz ZIP
using a SINGLE streaming HTTP Range request per file (~115 MB total).
"""

import io
import struct
import urllib.request
import zipfile
import zlib
from pathlib import Path

URL = "https://github.com/godotengine/godot/releases/download/4.8-stable/Godot_v4.8-stable_export_templates.tpz"
TARGETS = ["templates/android_debug.apk", "templates/version.txt"]


class HTTPRangeFile(io.RawIOBase):
    def __init__(self, url: str) -> None:
        req = urllib.request.Request(url, method="HEAD")
        with urllib.request.urlopen(req, timeout=30) as resp:
            self.final_url = resp.geturl()
            self.size = int(resp.headers["Content-Length"])
        self.pos = 0

    def readable(self) -> bool:
        return True

    def seekable(self) -> bool:
        return True

    def seek(self, offset: int, whence: int = io.SEEK_SET) -> int:
        if whence == io.SEEK_SET:
            self.pos = offset
        elif whence == io.SEEK_CUR:
            self.pos += offset
        elif whence == io.SEEK_END:
            self.pos = self.size + offset
        self.pos = max(0, min(self.pos, self.size))
        return self.pos

    def tell(self) -> int:
        return self.pos

    def read(self, n: int = -1) -> bytes:
        if self.pos >= self.size:
            return b""
        end = self.size - 1 if n < 0 else min(self.size - 1, self.pos + n - 1)
        req = urllib.request.Request(self.final_url, headers={"Range": f"bytes={self.pos}-{end}"})
        with urllib.request.urlopen(req, timeout=60) as resp:
            data = resp.read()
        self.pos += len(data)
        return data

    def readinto(self, b: bytearray | memoryview) -> int:
        data = self.read(len(b))
        n = len(data)
        b[:n] = data
        return n


def stream_member(raw: HTTPRangeFile, info: zipfile.ZipInfo, dst: Path) -> None:
    # Read 30-byte local file header to locate exact start of compressed payload.
    raw.seek(info.header_offset)
    lh = raw.read(30)
    _, _, _, _, _, _, _, _, _, fname_len, extra_len = struct.unpack("<IHHHHHIIIHH", lh)
    data_start = info.header_offset + 30 + fname_len + extra_len
    data_end = data_start + info.compress_size - 1

    req = urllib.request.Request(raw.final_url, headers={"Range": f"bytes={data_start}-{data_end}"})
    decomp = zlib.decompressobj(-zlib.MAX_WBITS) if info.compress_type == zipfile.ZIP_DEFLATED else None
    fetched = 0
    next_pct = 10

    with urllib.request.urlopen(req, timeout=120) as resp, open(dst, "wb") as out:
        while True:
            chunk = resp.read(256 * 1024)
            if not chunk:
                break
            fetched += len(chunk)
            out.write(decomp.decompress(chunk) if decomp else chunk)
            if info.compress_size > 1024 * 1024:
                pct = int((fetched / info.compress_size) * 100)
                if pct >= next_pct:
                    print(f"  {dst.name}: {pct}% ({fetched / (1024*1024):.1f}/{info.compress_size / (1024*1024):.1f} MB)", flush=True)
                    next_pct = pct + 10
        if decomp:
            out.write(decomp.flush())


def main() -> None:
    out_dir = Path.home() / ".local/share/godot/export_templates/4.8.stable"
    out_dir.mkdir(parents=True, exist_ok=True)
    raw = HTTPRangeFile(URL)
    remote = io.BufferedReader(raw, buffer_size=512 * 1024)
    print(f"Remote .tpz size: {raw.size / (1024*1024):.1f} MB", flush=True)
    with zipfile.ZipFile(remote) as zf:
        infos = [zf.getinfo(m) for m in TARGETS]
    for info in infos:
        dst = out_dir / Path(info.filename).name
        print(f"Streaming {info.filename} ({info.compress_size / (1024*1024):.1f} MB) -> {dst}", flush=True)
        stream_member(raw, info, dst)
    print("Done! Android debug template ready.", flush=True)


if __name__ == "__main__":
    main()
