#!/usr/bin/env python3
"""Mirror the historical statute material in /pub on the Legislature's FTP site.

    python3 -I tools/fetch_legis_pub.py <project root> [--list] [--dirs txconst,bccode,...]

ftp.legis.state.tx.us/pub holds, besides the current statute zips (which the
project takes from tcss.legis.texas.gov; see docs/SOURCES.md):

  txconst      the Texas Constitution as published 1995, 1997, 1999, 2003, 2008
  bccode, estatescode, inscode, occcode, sdcode, sdllcode, transcode
               the Texas Legislative Council's drafts of the nonsubstantive code
               revisions (Business & Commerce, Estates, Insurance, Occupations,
               Special District Local Laws, Transportation), HTML and Word
  ccr          a 2009 Code Construction Act / revision bill PDF (sb0001.pdf)
  UpdateBill   the 81st Legislature's code update bill (HTML and Word)

housevideo (video) and statutes (the current codes) are skipped by default.
The Texas Legislative Council asks bulk users to use this FTP site (see its
Acceptable_Use_FTP_Public_Site.txt). One connection, one file at a time, a pause
between files.

Writes  data/raw/legis-pub/<dir>/...         the files, paths as on the server
        data/raw/legis-pub/manifest.csv      remote path, size, date, local file, sha256, status

--list prints what would be fetched (and the total size) without fetching.
Resumable: a file already on disk with the server's size is not fetched again.
"""
import csv
import ftplib
import hashlib
import pathlib
import re
import sys
import time

HOST = "ftp.legis.state.tx.us"
PAUSE = 0.5
DEFAULT = ["txconst", "bccode", "estatescode", "inscode", "occcode", "sdcode", "sdllcode", "transcode",
           "ccr", "UpdateBill"]
# IIS "MS-DOS" listing: 05-02-97  01:37PM               604232 const.asc.95
LINE = re.compile(r"^(\d\d-\d\d-\d\d)\s+(\d\d:\d\d[AP]M)\s+(<DIR>|\d+)\s+(.+)$")


class Ftp:
    def __init__(self):
        self.ftp = None

    def conn(self):
        if self.ftp is None:
            self.ftp = ftplib.FTP(HOST, timeout=120)
            self.ftp.login()
        return self.ftp

    def reset(self):
        try:
            if self.ftp:
                self.ftp.close()
        finally:
            self.ftp = None

    def walk(self, path):
        lines = []
        self.conn().retrlines("LIST " + path, lines.append)
        time.sleep(PAUSE)
        for l in lines:
            m = LINE.match(l.strip())
            if not m:
                continue
            date, clock, size, name = m.groups()
            full = f"{path}/{name}"
            if size == "<DIR>":
                yield from self.walk(full)
            else:
                yield full, int(size), f"{date} {clock}"


def main(root, dirs, list_only):
    out = root / "data" / "raw" / "legis-pub"
    ftp = Ftp()
    files = []
    for d in dirs:
        files.extend(ftp.walk(f"/pub/{d}"))
    total = sum(s for _, s, _ in files)
    print(f"{len(files)} files, {total / 1e6:.1f} MB", flush=True)
    if list_only:
        for f, s, d in files:
            print(f"{s:>12} {d} {f}")
        return
    rows = []
    for i, (remote, size, date) in enumerate(files, 1):
        local = out / remote[len("/pub/"):]
        status = "already here"
        if not (local.exists() and local.stat().st_size == size):
            local.parent.mkdir(parents=True, exist_ok=True)
            status = ""
            for attempt in range(3):
                try:
                    tmp = local.with_name(local.name + ".part")
                    with open(tmp, "wb") as f:
                        ftp.conn().retrbinary("RETR " + remote, f.write)
                    tmp.replace(local)
                    status = "fetched"
                    break
                except ftplib.all_errors as e:
                    status = f"error: {e}"
                    ftp.reset()
                    time.sleep(5 * (attempt + 1))
            time.sleep(PAUSE)
        sha = hashlib.sha256(local.read_bytes()).hexdigest() if local.exists() else ""
        rows.append((remote, size, date, str(local.relative_to(root)) if local.exists() else "", sha, status))
        if i % 100 == 0:
            print(f"{i}/{len(files)}", flush=True)
    with open(out / "manifest.csv", "w", newline="") as f:
        w = csv.writer(f)
        w.writerow(["remote", "bytes", "server_date", "file", "sha256", "status"])
        w.writerows(rows)
    print({s: sum(1 for r in rows if r[5].split(":")[0] == s) for s in {r[5].split(":")[0] for r in rows}}, flush=True)


if __name__ == "__main__":
    a = sys.argv[1:]
    main(pathlib.Path(a[0]).resolve(),
         a[a.index("--dirs") + 1].split(",") if "--dirs" in a else DEFAULT,
         "--list" in a)
