#!/usr/bin/env python3
"""Fetch the TAC chapters not yet on disk from Cornell LII, with Carter's crawler.

    python3 -I tools/fetch_tac_lii.py <project root> [--group N] [--limit N] [TITLE:CHAPTER ...]

The SOS sends the TAC only one chapter per emailed document request, and its viewer refuses
scripts. Cornell's Legal Information Institute republishes the same rules (updated quarterly,
with each rule's source notes, which the SOS text files leave out) at addresses that follow
the TAC's structure:

    https://www.law.cornell.edu/regulations/texas/title-4/part-1/chapter-1            chapter
    https://www.law.cornell.edu/regulations/texas/title-4/part-1/chapter-1/subchapter-A
    https://www.law.cornell.edu/regulations/texas/4-Tex-Admin-Code-SS-1-1             rule 4 TAC §1.1

Its robots.txt allows these paths and asks for 10 seconds between requests. The crawler
(~/Code/crawler, or $CRAWLER) does the fetching: one request at a time, robots.txt obeyed,
its own User-Agent, every page kept in its archive. This script only picks the URLs and
reads back what the crawler extracted.

Chapters come from data/raw/tac/index/chapters.csv (on_disk = no), or from TITLE:CHAPTER
arguments, --group at a time (default 10): their chapter pages, then the subchapter and
division pages those list, then the rule pages. Written under data/raw/tac-lii/ (gitignored):

    pages.jsonl    every page fetched: url, status, item (the crawler's extracted fields)
    rules.jsonl    one line per rule: title, part, chapter, subchapter, division, label,
                   heading, text, notes, url

Rerunning skips pages already in pages.jsonl, so a stopped run picks up where it left off.
`python3 -I tools/tac.py .` then adds these rules to data/derived/text/TAC-<title>.jsonl,
behind any copy of the same rule from an SOS document request.

Pages are untrusted: only the fields below are read, and HTML is turned into text with the
standard library's parser.
"""
import csv
import html.parser
import json
import os
import pathlib
import re
import sqlite3
import subprocess
import sys
import tempfile

BASE = "https://www.law.cornell.edu/regulations/texas/"
DELAY_MS = 10000  # robots.txt: Crawl-delay: 10
FIELDS = ["links[]=#main a::attr(href)", "h1=h1::text", "crumbs[]=li.breadcrumb-item a::text",
          "text=div.statereg-text::html", "notes=div.statereg-notes::html"]
RULE = re.compile(r"^" + re.escape(BASE) + r"(\d+)-Tex-Admin-Code-SS-(\d+[A-Za-z]?)-([0-9A-Za-z]+(?:-[0-9A-Za-z]+)*)$")
BATCH = 200


def crawler():
    c = os.environ.get("CRAWLER") or str(pathlib.Path.home() / "Code/crawler/target/release/crawler")
    if not pathlib.Path(c).exists():
        sys.exit(f"crawler not found at {c}: build it with `cargo build --release` in ~/Code/crawler, or set CRAWLER")
    return c


def archive():
    return pathlib.Path.home() / "Code/crawler/archive"


def from_archive(urls):
    """The latest 200 for each URL whose item was extracted with FIELDS."""
    db = archive() / "archive.sqlite3"
    out = {}
    if not db.exists():
        return out
    con = sqlite3.connect(f"file:{db}?mode=ro", uri=True)
    try:
        for u in urls:
            for status, item in con.execute(
                    "select status, item from pages where url = ? order by fetched_at desc", (u,)):
                it = json.loads(item) if item else None
                if status == 200 and it and "crumbs" in it:
                    out[u] = {"url": u, "status": 200, "item": it}
                    break
                if status == 404:
                    out[u] = {"url": u, "status": 404, "item": None}
                    break
    finally:
        con.close()
    return out


def crawl(urls, pages_file, done):
    """Fetch urls (not already done), append their records to pages_file, update done."""
    urls = [u for u in dict.fromkeys(urls) if u not in done]
    for i in range(0, len(urls), BATCH):
        batch = urls[i:i + BATCH]
        for fresh in (False, True):
            todo = [u for u in batch if u not in done]
            if not todo:
                break
            with tempfile.TemporaryDirectory() as tmp:
                lst = pathlib.Path(tmp) / "urls.txt"
                lst.write_text("\n".join(todo) + "\n")
                cmd = [crawler(), "--url-list", str(lst), "-d", "0", "--delay-ms", str(DELAY_MS),
                       "--archive", str(archive()), "--no-probe", "--contact-pages", "0", "--no-ip-info",
                       "--no-contacts", "--no-phones", "--no-socials", "--no-addresses", "--no-topics",
                       "-o", str(pathlib.Path(tmp) / "out.jsonl")]
                if not fresh:
                    cmd += ["--max-age", "30d"]
                for f in FIELDS:
                    cmd += ["-e", f]
                r = subprocess.run(cmd, stdout=subprocess.DEVNULL, stderr=subprocess.PIPE, text=True)
                summary = [l for l in r.stderr.splitlines() if " fetched, " in l]
                print(("fresh " if fresh else "") + (summary[-1].strip() if summary else f"crawler exit {r.returncode}"),
                      flush=True)
                blocked = re.search(r"(\d+) blocked by robots", summary[-1] if summary else "")
                if blocked and int(blocked.group(1)):
                    sys.exit("robots.txt blocked a request: stopping (see the crawler's blocks.jsonl)")
            got = from_archive(todo)
            with open(pages_file, "a") as f:
                for u, rec in got.items():
                    f.write(json.dumps(rec) + "\n")
                    done[u] = rec
        missing = [u for u in batch if u not in done]
        if missing:
            print(f"{len(missing)} pages not fetched, e.g. {missing[0]}", flush=True)


class Text(html.parser.HTMLParser):
    BLOCK = {"p", "div", "br", "li", "tr", "h1", "h2", "h3", "h4", "h5", "h6", "table", "note"}

    def __init__(self):
        super().__init__(convert_charrefs=True)
        self.parts = []

    def handle_starttag(self, tag, attrs):
        if tag in self.BLOCK:
            self.parts.append("\n")
        elif tag in ("td", "th"):
            self.parts.append(" | ")

    def handle_endtag(self, tag):
        if tag in self.BLOCK:
            self.parts.append("\n")

    def handle_data(self, data):
        self.parts.append(re.sub(r"\s+", " ", data))  # line breaks in the HTML source are not text

    def text(self):
        lines = (" ".join(l.split()) for l in "".join(self.parts).split("\n"))
        return "\n".join(l.strip(" |") for l in lines if l.strip(" |"))


def to_text(fragment):
    t = Text()
    t.feed(fragment or "")
    t.close()
    # LII writes "§ 771.055" and "region ;" where the SOS text has "§771.055" and "region;"
    text = re.sub(r"(§§?) (?=\d)", r"\1", t.text())
    return re.sub(r" ([;,.:)])", r"\1", text)


def is_listing(rec, url):
    """LII answers a chapter it does not have with its TAC index page and a 200."""
    if not rec or rec["status"] != 200:
        return False
    last = url.rstrip("/").rsplit("/", 1)[-1]  # chapter-251, subchapter-A, division-1
    kind, _, num = last.partition("-")
    h1 = " ".join((rec["item"].get("h1") or "").split())
    return h1.lower().startswith(f"{kind} {num} ".lower())


def crumb(crumbs, kind):
    for c in crumbs or []:
        m = re.match(kind + r"\s+(\S+)\s+-\s+", c)
        if m:
            return m.group(1)
    return ""


def rules_file(pages, out):
    n = 0
    tmp = out.with_name(out.name + ".part")  # renamed over `out` when whole, so tac.py never reads half
    with open(tmp, "w") as f:
        for u, rec in sorted(pages.items()):
            m = RULE.match(u)
            if not m or rec["status"] != 200:
                continue
            it = rec["item"]
            title, chapter, rest = m.groups()
            label = f"{chapter}.{rest.replace('-', '.')}"
            h1 = " ".join((it.get("h1") or "").split())
            hm = re.match(r"\d+ Tex\. Admin\. Code §\s*(\S+)\s*(?:-\s*(.*))?$", h1)
            if hm and hm.group(1) != label:
                label = hm.group(1)
            notes = to_text(it.get("notes"))
            notes = re.sub(r"^Notes\n", "", notes)
            notes = re.sub(r"^\d+ Tex\. Admin\. Code §\s*\S+\n", "", notes)
            f.write(json.dumps({
                "title": title, "part": crumb(it.get("crumbs"), "Part"), "chapter": chapter,
                "subchapter": crumb(it.get("crumbs"), "Subchapter"), "division": crumb(it.get("crumbs"), "Division"),
                "label": label, "heading": (hm.group(2) or "") if hm else h1, "text": to_text(it.get("text")),
                "notes": notes, "url": u}) + "\n")
            n += 1
    os.replace(tmp, out)
    return n


def main(root, args):
    group, limit, picks = 10, None, []
    it = iter(args)
    for a in it:
        if a == "--group":
            group = int(next(it))
        elif a == "--limit":
            limit = int(next(it))
        else:
            picks.append(tuple(a.split(":")))
    raw = root / "data" / "raw" / "tac-lii"
    raw.mkdir(parents=True, exist_ok=True)
    rows = list(csv.DictReader(open(root / "data" / "raw" / "tac" / "index" / "chapters.csv")))
    if picks:
        chapters = [r for r in rows if (r["title"], r["chapter"]) in set(picks)]
    else:
        # every chapter the SOS has not delivered whole. Not the on_disk column: it also counts
        # a chapter LII has only partly given, and pages already fetched are skipped anyway.
        sos = set()
        for f in (root / "data" / "derived" / "text").glob("TAC-*.jsonl"):
            with open(f) as h:
                sos |= {(r["title"], r["chapter"]) for r in map(json.loads, h) if r.get("source") == "sos"}
        chapters = [r for r in rows if (r["title"], r["chapter"]) not in sos]
    if limit:
        chapters = chapters[:limit]
    pages_file = raw / "pages.jsonl"
    done = {}
    if pages_file.exists():
        for line in open(pages_file):
            rec = json.loads(line)
            done[rec["url"]] = rec
    print(len(chapters), "chapters to fetch;", len(done), "pages already fetched", flush=True)

    for g in range(0, len(chapters), group):
        chunk = chapters[g:g + group]
        print("chapters", ", ".join(f"{r['title']}:{r['chapter']}" for r in chunk), flush=True)
        listing = [f"{BASE}title-{r['title']}/part-{r['part']}/chapter-{r['chapter']}" for r in chunk]
        rule_urls = []
        while listing:
            crawl(listing, pages_file, done)
            deeper = []
            for u in listing:
                rec = done.get(u)
                if not is_listing(rec, u):
                    continue
                t = re.search(r"title-(\d+)/part-\d+/chapter-(\d+[A-Za-z]?)", u)
                for link in rec["item"].get("links") or []:
                    link = link.split("#")[0]
                    if link.startswith(u + "/") and link != u:
                        deeper.append(link)  # a subchapter or division of this listing
                    else:
                        m = RULE.match(link)
                        if m and t and m.group(1) == t.group(1) and m.group(2) == t.group(2):
                            rule_urls.append(link)
            listing = [u for u in dict.fromkeys(deeper) if u not in done]
        crawl(rule_urls, pages_file, done)
        n = rules_file(done, raw / "rules.jsonl")
        print(f"{n} rules in data/raw/tac-lii/rules.jsonl", flush=True)
    missing = [r for r in chapters
               if not is_listing(done.get(u := f"{BASE}title-{r['title']}/part-{r['part']}/chapter-{r['chapter']}"), u)]
    if missing:
        print("chapters LII does not have:", ", ".join(f"{r['title']}:{r['chapter']}" for r in missing))


if __name__ == "__main__":
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    main(pathlib.Path(sys.argv[1]), sys.argv[2:])
