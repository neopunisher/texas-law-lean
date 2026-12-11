#!/usr/bin/env python3
"""Download the Texas Register issues the Secretary of State still serves.

    python3 -I tools/fetch_texas_register.py <project root> [--limit N] [--no-pdf]

The Secretary of State publishes the Texas Register weekly at
www.sos.texas.gov. The site keeps the current issue and about one year of
previous issues, each as HTML sections and as PDF sections, listed on
/rules-and-meetings/texreg-previous-issues. Older issues (Volume 1, 1976, on)
are only at UNT's Portal to Texas History, whose robots.txt disallows ClaudeBot;
this script does not go there.

robots.txt on www.sos.texas.gov allows these paths (checked at start, and every
URL is checked against it). One connection, one file at a time, a pause between
requests, an honest User-Agent.

Writes  data/raw/texas-register/index/previous-issues.html, current-issue.html
        data/raw/texas-register/<YYYY-MM-DD>/issue-html.html, issue-pdf.html
        data/raw/texas-register/<YYYY-MM-DD>/html/<Section>/<file>.html
        data/raw/texas-register/<YYYY-MM-DD>/pdf/<file>.pdf
        data/raw/texas-register/manifest.csv   every file: issue, kind, url, path, bytes, sha256, status

Resumable: a file already on disk is not fetched again (index pages are).
"""
import csv
import datetime
import hashlib
import html
import pathlib
import re
import sys
import time
import urllib.error
import urllib.parse
import urllib.request
import urllib.robotparser

BASE = "https://www.sos.texas.gov"
UA = "texas-law-research (+https://cartercole.net/bot)"
PAUSE = 1.0
FILES = re.compile(r'href="(/sites/default/files/register/[^"#]+)')
ISSUE = re.compile(r'href="/texas-register/previous-issue/(\d{4}-\d{2}-\d{2})/html"')


class Client:
    def __init__(self):
        self.robots = urllib.robotparser.RobotFileParser(BASE + "/robots.txt")
        req = urllib.request.Request(BASE + "/robots.txt", headers={"User-Agent": UA})
        with urllib.request.urlopen(req, timeout=60) as r:
            self.robots.parse(r.read().decode("utf-8", "replace").splitlines())
        self.last = 0.0

    def get(self, url):
        if not self.robots.can_fetch(UA, url):
            raise PermissionError("robots.txt disallows " + url)
        wait = self.last + PAUSE - time.time()
        if wait > 0:
            time.sleep(wait)
        req = urllib.request.Request(url, headers={"User-Agent": UA})
        try:
            for attempt in range(3):
                try:
                    with urllib.request.urlopen(req, timeout=120) as r:
                        return r.read()
                except urllib.error.HTTPError as e:
                    if e.code in (429, 500, 502, 503, 504) and attempt < 2:
                        time.sleep(30 * (attempt + 1))
                        continue
                    raise
                except (urllib.error.URLError, TimeoutError):
                    if attempt < 2:
                        time.sleep(10 * (attempt + 1))
                        continue
                    raise
        finally:
            self.last = time.time()


def local_name(issue_dir, path):
    """/sites/default/files/register/issue-xxxx-2026-12-04/html/December42026/Adopted%20Rules/1.ADMIN.html
    -> <issue>/html/Adopted Rules/1.ADMIN.html"""
    parts = [urllib.parse.unquote(p) for p in path.split("/")]
    i = parts.index("register")
    rest = parts[i + 2:]          # drop register/issue-...
    if rest and rest[0] == "html" and len(rest) > 2:
        rest = [rest[0]] + rest[2:]  # drop the December42026 folder
    elif rest and rest[0] == "pdf" and len(rest) > 2:
        rest = [rest[0]] + rest[2:]  # drop the 1204 folder
    safe = [re.sub(r"[^A-Za-z0-9 ._()&,-]", "_", p) for p in rest]
    return issue_dir.joinpath(*safe)


def current_issue_date(page):
    text = re.sub(r"\s+", " ", re.sub(r"<[^>]+>", " ", html.unescape(page)))
    m = re.search(r"Texas Register ([A-Z][a-z]+ \d{1,2}, \d{4}) Volume", text)
    if not m:
        return None
    return datetime.datetime.strptime(m.group(1), "%B %d, %Y").date().isoformat()


def main(root, limit, want_pdf):
    out = root / "data" / "raw" / "texas-register"
    (out / "index").mkdir(parents=True, exist_ok=True)
    c = Client()
    rows = []

    prev = c.get(BASE + "/rules-and-meetings/texreg-previous-issues").decode("utf-8", "replace")
    (out / "index" / "previous-issues.html").write_text(prev)
    cur_html = c.get(BASE + "/texas-register/html/current-issues").decode("utf-8", "replace")
    (out / "index" / "current-issue.html").write_text(cur_html)
    cur_pdf = c.get(BASE + "/texas-register/pdf/current-issues").decode("utf-8", "replace")
    (out / "index" / "current-issue-pdf.html").write_text(cur_pdf)

    issues = []
    cur = current_issue_date(cur_html)
    if cur:
        issues.append((cur, cur_html, cur_pdf))
    for d in dict.fromkeys(ISSUE.findall(prev)):
        if d != cur:
            issues.append((d, None, None))
    if limit:
        issues = issues[:limit]
    print(f"{len(issues)} issues", flush=True)

    for n, (date, page_html, page_pdf) in enumerate(issues, 1):
        idir = out / date
        idir.mkdir(exist_ok=True)
        pages = {}
        for kind, page, url in (("html", page_html, f"{BASE}/texas-register/previous-issue/{date}/html"),
                                ("pdf", page_pdf, f"{BASE}/texas-register/previous-issue/{date}/pdf")):
            if kind == "pdf" and not want_pdf:
                continue
            f = idir / f"issue-{kind}.html"
            if page is None:
                if f.exists() and f.stat().st_size > 0:
                    page = f.read_text()
                else:
                    page = c.get(url).decode("utf-8", "replace")
            f.write_text(page)
            pages[kind] = page
        for kind, page in pages.items():
            links = [p for p in dict.fromkeys(FILES.findall(page)) if f"/{kind}/" in p]
            for path in links:
                url = BASE + path
                dest = local_name(idir, path)
                status = "already here"
                if not (dest.exists() and dest.stat().st_size > 0):
                    dest.parent.mkdir(parents=True, exist_ok=True)
                    try:
                        data = c.get(url)
                        tmp = dest.with_name(dest.name + ".part")
                        tmp.write_bytes(data)
                        tmp.replace(dest)
                        status = "fetched"
                    except (urllib.error.URLError, PermissionError, TimeoutError) as e:
                        status = f"error: {e}"
                if dest.exists():
                    data = dest.read_bytes()
                    rows.append((date, kind, url, str(dest.relative_to(root)), len(data),
                                 hashlib.sha256(data).hexdigest(), status))
                else:
                    rows.append((date, kind, url, "", 0, "", status))
        print(f"{n}/{len(issues)} {date}: {sum(1 for r in rows if r[0] == date)} files", flush=True)

    with open(out / "manifest.csv", "w", newline="") as f:
        w = csv.writer(f)
        w.writerow(["issue", "kind", "url", "file", "bytes", "sha256", "status"])
        w.writerows(rows)
    total = sum(r[4] for r in rows)
    print(f"{len(rows)} files, {total / 1e6:.1f} MB; "
          f"{sum(1 for r in rows if r[6] == 'fetched')} fetched, "
          f"{sum(1 for r in rows if r[6].startswith('error'))} errors", flush=True)


if __name__ == "__main__":
    a = sys.argv[1:]
    main(pathlib.Path(a[0]).resolve(),
         int(a[a.index("--limit") + 1]) if "--limit" in a else 0,
         "--no-pdf" not in a)
