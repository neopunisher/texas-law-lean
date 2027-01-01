#!/usr/bin/env python3
"""Download the enrolled bill texts the statutes link to, from the Legislature's FTP site.

    python3 -I tools/fetch_session_laws.py <project root> [--limit N]

The statute HTML links every source note to a bill's enrolled text on
capitol.texas.gov/tlodocs/. That folder is closed to robots (robots.txt:
Disallow: /TLODOCS/), and the Texas Legislative Council asks bulk users to take
the same files from its anonymous FTP site instead (see the site's
Acceptable_Use_FTP_Public_Site.txt). This script does that: one connection,
one file at a time, a short pause between files.

Writes  data/raw/session-laws/<session>/<FILE>.htm      e.g. 89R/SB01646F.htm
        data/raw/session-laws/manifest.csv               every linked document and what happened to it

Resumable: a file already on disk is not fetched again. A link known to be wrong
in the statute HTML (WRONG_LINKS) is recorded as such once the bill the note
names is on disk.
"""
import collections
import csv
import ftplib
import pathlib
import re
import sys
import time

HOST = "ftp.legis.state.tx.us"
PAUSE = 0.25
TYPES = {
    "HB": "house_bills", "SB": "senate_bills",
    "HJR": "house_joint_resolutions", "SJR": "senate_joint_resolutions",
    "HCR": "house_concurrent_resolutions", "SCR": "senate_concurrent_resolutions",
    "HR": "house_resolutions", "SR": "senate_resolutions",
    # the statutes link joint resolutions by their FTP file names: HJ00099F, not HJR00099F
    "HJ": "house_joint_resolutions", "SJ": "senate_joint_resolutions",
    "HC": "house_concurrent_resolutions", "SC": "senate_concurrent_resolutions",
}
LINK = re.compile(r'href="https?://[^"/]+/tlodocs/([^/]+)/billtext/html/([^"]+?)"', re.I)
NAME = re.compile(r"^([A-Z]+?)(\d{5})([A-Z])$")
# Links in the statute HTML that name a file that does not exist, and the bill the
# source note beside the link names instead (docs/SOURCES.md).
WRONG_LINKS = {
    ("88R", "HB02688F"): ("89R", "HB02688F"),  # "89th Leg. ... H.B. 2688": wrong session
    ("89R", "SB01778F"): ("89R", "HB01778F"),  # "H.B. 1778": wrong chamber
    ("83R", "HB04281F"): ("85R", "HB04281F"),  # "85th Leg. ... H.B. 4281": wrong session
}


def linked_documents(root):
    docs = collections.Counter()
    for f in (root / "data" / "raw" / "html").rglob("*.htm"):
        if re.search(r"old|copy", f.name, re.I):
            continue
        for session, name in LINK.findall(f.read_text(encoding="utf-8", errors="replace")):
            docs[(session.upper(), name.upper().rsplit(".", 1)[0])] += 1
    return docs


def group_dir(kind, number):
    lo = (number // 100) * 100
    hi = lo + 99
    lo = max(lo, 1)
    return f"{kind}{lo:05d}_{kind}{hi:05d}"


class Ftp:
    def __init__(self):
        self.ftp = None
        self.listings = {}

    def conn(self):
        if self.ftp is None:
            self.ftp = ftplib.FTP(HOST, timeout=60)
            self.ftp.login()
        return self.ftp

    def reset(self):
        try:
            if self.ftp:
                self.ftp.close()
        finally:
            self.ftp = None

    def listing(self, path):
        if path not in self.listings:
            try:
                self.listings[path] = {n.rsplit("/", 1)[-1].upper(): n.rsplit("/", 1)[-1] for n in self.conn().nlst(path)}
            except ftplib.error_perm:
                self.listings[path] = {}
            time.sleep(PAUSE)
        return self.listings[path]

    def get(self, remote, local):
        tmp = local.with_suffix(".part")
        with open(tmp, "wb") as f:
            self.conn().retrbinary("RETR " + remote, f.write)
        tmp.replace(local)


def main(root, limit):
    out = root / "data" / "raw" / "session-laws"
    out.mkdir(parents=True, exist_ok=True)
    docs = linked_documents(root)
    # most-cited first, so a partial run covers the most source notes
    order = sorted(docs, key=lambda k: (-docs[k], k))
    todo = order[:limit] if limit else order
    print(f"{len(docs)} linked documents; fetching {len(todo)}", flush=True)
    ftp = Ftp()
    rows, n_new, n_have = [], 0, 0
    for i, (session, name) in enumerate(todo, 1):
        m = NAME.match(name)
        if not m or m.group(1) not in TYPES:
            rows.append((session, name, docs[(session, name)], "", "name not understood"))
            continue
        kind, number = m.group(1), int(m.group(2))
        local = out / session / f"{name}.htm"
        if local.exists() and local.stat().st_size > 0:
            n_have += 1
            rows.append((session, name, docs[(session, name)], str(local.relative_to(root)), "already here"))
            continue
        right = WRONG_LINKS.get((session, name))
        if right and (out / right[0] / f"{right[1]}.htm").exists():
            rows.append((session, name, docs[(session, name)], "",
                         f"link wrong in statute HTML; correct bill {right[0]}/{right[1]} on disk"))
            continue
        local.parent.mkdir(parents=True, exist_ok=True)
        folder = f"/bills/{session}/billtext/html/{TYPES[kind]}/{group_dir(kind, number)}"
        status = ""
        for attempt in range(3):
            try:
                listing = ftp.listing(folder)
                real = listing.get(name + ".HTM")
                if not real:
                    status = "not on the FTP site"
                    break
                ftp.get(f"{folder}/{real}", local)
                status = "fetched"
                n_new += 1
                break
            except (ftplib.all_errors) as e:
                status = f"error: {e}"
                ftp.reset()
                time.sleep(5 * (attempt + 1))
        rows.append((session, name, docs[(session, name)], str(local.relative_to(root)) if status == "fetched" else "", status))
        time.sleep(PAUSE)
        if i % 250 == 0:
            print(f"{i}/{len(todo)}: {n_new} fetched, {n_have} already here", flush=True)
    with open(out / "manifest.csv", "w", newline="") as f:
        w = csv.writer(f)
        w.writerow(["session", "document", "links_from_statutes", "file", "status"])
        w.writerows(rows)
    print(collections.Counter(r[4].split(":")[0] for r in rows), flush=True)


if __name__ == "__main__":
    a = sys.argv[1:]
    main(pathlib.Path(a[0]).resolve(), int(a[a.index("--limit") + 1]) if "--limit" in a else 0)
