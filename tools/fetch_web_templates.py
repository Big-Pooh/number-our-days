#!/usr/bin/env python3
"""Fetch ONLY the Web (no-threads) export templates for Godot 4.7.2, OUTSIDE the repo.

The full export_templates.tpz is ~1.3 GB. This reads its zip directory with HTTP Range
requests and pulls just version.txt + web_nothreads_{release,debug}.zip (~20 MB) into
Godot's template folder: ${XDG_DATA_HOME:-~/.local/share}/godot/export_templates/4.7.2.stable/.

Usage: python3 -I tools/fetch_web_templates.py [target_dir]
Never writes inside the repo (refuses a target under it). Standard library only.
"""
import io
import os
import sys
import urllib.request
import zipfile

VERSION = "4.7.2.stable"
URL = ("https://github.com/godotengine/godot-builds/releases/download/4.7.2-stable/"
       "Godot_v4.7.2-stable_export_templates.tpz")
WANTED = ("version.txt", "web_nothreads_release.zip", "web_nothreads_debug.zip")


class HttpFile(io.RawIOBase):
    """A read-only, seekable file over HTTP Range requests (enough for zipfile)."""

    def __init__(self, url: str):
        self.url = url
        self.pos = 0
        head = urllib.request.urlopen(urllib.request.Request(url, method="HEAD"), timeout=60)
        self.size = int(head.headers["Content-Length"])

    def seekable(self):
        return True

    def readable(self):
        return True

    def tell(self):
        return self.pos

    def seek(self, offset, whence=0):
        base = {0: 0, 1: self.pos, 2: self.size}[whence]
        self.pos = base + offset
        return self.pos

    def read(self, n=-1):
        if n is None or n < 0:
            n = self.size - self.pos
        if n == 0 or self.pos >= self.size:
            return b""
        end = min(self.size, self.pos + n) - 1
        req = urllib.request.Request(self.url, headers={"Range": "bytes=%d-%d" % (self.pos, end)})
        data = urllib.request.urlopen(req, timeout=120).read()
        self.pos += len(data)
        return data


def main() -> int:
    data_home = os.environ.get("XDG_DATA_HOME") or os.path.expanduser("~/.local/share")
    target = sys.argv[1] if len(sys.argv) > 1 else os.path.join(data_home, "godot", "export_templates", VERSION)
    target = os.path.abspath(target)
    repo = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
    if target == repo or target.startswith(repo + os.sep):
        print("REFUSED: templates must live outside the repo (%s)" % target)
        return 1
    os.makedirs(target, exist_ok=True)
    archive = zipfile.ZipFile(HttpFile(URL))
    got = 0
    for name in archive.namelist():
        base = name.rsplit("/", 1)[-1]
        if base in WANTED:
            data = archive.read(name)  # zipfile checks the CRC of every member it reads
            if base.endswith(".zip"):
                bad = zipfile.ZipFile(io.BytesIO(data)).testzip()
                if bad is not None:
                    print("FAILED: %s is corrupt (%s)" % (base, bad))
                    return 1
            final = os.path.join(target, base)
            with open(final + ".part", "wb") as out:
                out.write(data)
            os.replace(final + ".part", final)  # never leave a half-written template behind
            print("fetched", base)
            got += 1
    if got != len(WANTED):
        print("FAILED: found %d of %d template files" % (got, len(WANTED)))
        return 1
    print("templates ready in", target)
    return 0


if __name__ == "__main__":
    sys.exit(main())
