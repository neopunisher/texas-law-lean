#!/usr/bin/env python3
"""Fetch the opinions the Supreme Court of Texas hands down on one orders day.

    python3 -I tools/fetch_scotx.py . 2026-12-04

Reads the day's "orders and opinions" page on txcourts.gov, downloads every
opinion PDF it links (and the orders list and case summaries) to
data/raw/scotx/<day>/pdf/, converts each with `pdftotext -layout` to
data/raw/scotx/<day>/txt/, and writes manifest.csv. One request at a time,
with a pause; robots.txt is read first. Files already on disk are not fetched
again.
"""
import csv
import datetime
import hashlib
import html
import pathlib
import re
import subprocess
import sys
import time
import urllib.parse
import urllib.request
import urllib.robotparser

HOST = "https://www.txcourts.gov"
UA = "texas-law-research (+https://cartercole.net/bot)"
PAUSE = 3


def get(url, robots):
    if not robots.can_fetch(UA, url):
        sys.exit(f"robots.txt disallows {url}")
    req = urllib.request.Request(url, headers={"User-Agent": UA})
    with urllib.request.urlopen(req, timeout=120) as r:
        data = r.read()
    time.sleep(PAUSE)
    return data


def main(root, day):
    d = datetime.date.fromisoformat(day)
    month = d.strftime("%B").lower()
    page_url = f"{HOST}/supreme/orders-opinions/{d.year}/{month}/{month}-{d.day}-{d.year}/"
    out = pathlib.Path(root) / "data/raw/scotx" / day
    (out / "pdf").mkdir(parents=True, exist_ok=True)
    (out / "txt").mkdir(exist_ok=True)

    robots = urllib.robotparser.RobotFileParser(f"{HOST}/robots.txt")
    robots.parse(get_robots().splitlines())
    page = get(page_url, robots).decode("utf-8", "replace")
    (out / "page.html").write_text(page)

    links = []
    for href, label in re.findall(r'<a\b[^>]*href="(/media/\d+/[^"]+\.pdf)"[^>]*>(.*?)</a>', page, re.S):
        name = href.rsplit("/", 1)[1]
        # The footer links the court's budget and leave policies; skip those.
        if not (re.match(r"\d{6}", name) or name.startswith(("case-summaries", "supreme-court-of-texas-orders"))):
            continue
        text = html.unescape(re.sub(r"<[^>]+>", "", label)).strip()
        if href not in [h for h, _ in links]:
            links.append((href, text))

    rows = []
    for href, label in links:
        name = re.sub(r"[^A-Za-z0-9_.-]", "_", href.rsplit("/", 1)[1])
        pdf = out / "pdf" / name
        url = urllib.parse.urljoin(HOST, href)
        if not pdf.exists():
            data = get(url, robots)
            if not data.startswith(b"%PDF"):
                sys.exit(f"{url} is not a PDF")
            pdf.write_bytes(data)
        txt = out / "txt" / (pdf.stem + ".txt")
        subprocess.run(["pdftotext", "-layout", str(pdf), str(txt)], check=True)
        data = pdf.read_bytes()
        rows.append((name, url, label, len(data), hashlib.sha256(data).hexdigest()))
        print(f"{name}  {len(data):,} bytes")

    with open(out / "manifest.csv", "w", newline="") as f:
        w = csv.writer(f)
        w.writerow(["file", "url", "link_text", "bytes", "sha256"])
        w.writerows(rows)
    print(f"{len(rows)} PDFs from {page_url}")


def get_robots():
    req = urllib.request.Request(f"{HOST}/robots.txt", headers={"User-Agent": UA})
    with urllib.request.urlopen(req, timeout=60) as r:
        return r.read().decode("utf-8", "replace")


if __name__ == "__main__":
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    main(sys.argv[1], sys.argv[2])
