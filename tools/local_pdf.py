#!/usr/bin/env python3
"""One reader for codes a city or county posts as PDFs: one file per chapter, or one for the whole code.

    python3 -I tools/local_pdf.py <project root> <jurisdiction id> [...]
    python3 -I tools/local_pdf.py <project root> --all     # every saved code this reader has been told about

Reads   data/raw/local/<id>/*.pdf     (recorded in local/manifests/<id>.json)
Writes  TxLaw/Local/<lean_name>/, results/local/<id>/, data/derived/local/<id>/text.jsonl
        (see tools/local_lean.py)

It reads the text layer with `pdftotext -layout`; a scanned PDF with no text is reported and
skipped, not guessed at. A section heading is a line that starts, at the left margin, with one of
"Section 1.01", "Sec. 5-12.", "SECTION 1.", "§ 5-12", "464.061"; the reader picks the style a document uses
most. A file whose section numbers run under several chapters is read as a whole code and cut into
chapters by number. Pages headed "Contents" (or "Table of Contents") give the chapter's own list of sections,
which is checked against the headings found; pages of ordinance history are skipped.
"""
import collections
import json
import pathlib
import re
import subprocess
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import local_lean  # noqa: E402
from local import read_csv  # noqa: E402

NUM = r"(?P<num>\d{1,4}[A-Z]?(?:[.-]\d{1,4}[A-Z]?){0,3})"
STYLES = {
    "Section": re.compile(r"^ {0,6}Sections?\s+" + NUM + r"(?:\s*(?:—|–|-| through )\s*(?P<to>\d{1,4}[.-]\d{1,4}[A-Z]?))?"
                          r"\.?(?:\s+[-–—]\s+|\s+|$)(?P<head>.*)$"),
    "SECTION": re.compile(r"^ {0,6}SECTION\s+" + NUM + r"\.?(?:\s*[-–—]\s*|\s+|$)(?P<head>.*)$"),
    "Sec.": re.compile(r"^ {0,6}(?:Secs?|SECS?)(?:\.\s*|\s+)" + NUM + r"(?:\s*(?:—|–|,| through )\s*(?P<to>\d{1,4}[A-Z]?(?:[.-]\d{1,4}[A-Z]?){0,3}))?"
                       r"[.:]?(?:\s*[-–—]\s*|\s+|$)(?P<head>.*)$"),
    # "464.061   Regulatory Process ...": the number alone, as Travis County prints it
    "number": re.compile(r"^ {0,6}(?P<num>\d{1,4}\.\d{3,4})\.?\s{2,}(?P<head>[A-Z\"“\[(].*)$"),
    "§": re.compile(r"^ {0,6}§\s*" + NUM + r"\.?(?:\s*[-–—]\s*|\s+|$)(?P<head>.*)$"),
}
ARTICLE = re.compile(r"^\s*ARTICLE\s+([IVXL]+(?:-?[A-Z])?|\d+[A-Z]?)\b\.?\s*(.*)$")
PARA = re.compile(r"^\s*\((\d{1,3}|[a-z]{1,2}|[A-Z]{1,2})\)\s")
FOOTER = re.compile(r"^\s*(?:ARTICLE\s+\w+\s*[-–]\s*\d+|[ivxlc]+|\d{1,4}|\d{1,3}-\d{1,3}|Page\s+\d+(?:\s+of\s+\d+)?)\s*$"
                    r"|^.{3,70}Code of Ordinances\s{3,}(?:Chapter|Appendix)\b"
                    r"|^\s*\d{4} S-\d+\s*$|^ {10,}[A-Z][A-Za-z ,;'/-]+\s{10,}\d+[A-Z]?\s*$"
                    r"|^\s*§ [\d.]+\s{5,}[A-Z][A-Z ,;&'-]+(?:\s+§(?: [\d.]+)?)?\s*$")     # supplement marks
LEADERS = re.compile(r"\.{5,}|(?:\. ){5,}")       # a line of a table of contents
CHAPTER = re.compile(r"\b(?:CHAPTER|Chapter)\s+(\d{1,3})\s*(?::|[-–—]|\.(?=\s))?\s+(?P<title>[A-Z][A-Za-z ,;&’'()/-]{3,80}?)"
                     r"\s*(?:\.{3,}.*|\s\d+)?$")


def pdf_pages(path):
    """The text layer, one string per page. Large files are slow to read, so the text is kept
    beside the PDF (in data/raw, which git ignores) until the PDF changes."""
    cache = path.with_suffix(".layout.txt")
    if cache.exists() and cache.stat().st_mtime >= path.stat().st_mtime:
        return cache.read_text(encoding="utf-8").split("\f")
    out = subprocess.run(["pdftotext", "-layout", "-enc", "UTF-8", str(path), "-"], capture_output=True, check=True).stdout
    text = out.decode("utf-8", "replace")
    cache.write_text(text, encoding="utf-8")
    return text.split("\f")


def page_kind(lines):
    top = [l.strip() for l in lines if l.strip()]
    head = top[:4]
    if any(re.fullmatch(r"(?:.*\s{3,})?Contents|TABLE OF CONTENTS|Contents", l, re.I) for l in head):
        return "contents"
    if any(re.fullmatch(r"(?:.*\s{3,})?History", l) for l in head) and any("ORDINANCE HISTORY" in l for l in top):
        return "history"
    # tables that list old ordinances or sections against new ones are not the code
    if any(re.search(r"(?:DISPOSITION|COMPARATIVE) TABLE|ORDINANCE (?:DISPOSITION|COMPARATIVE)|PARALLEL REFERENCES|Disposition Table|Comparative Table", l)
           for l in head):
        return "history"
    return "body"


def running_heads(pages):
    """Lines repeated at the top or foot of many pages: the running header."""
    c = collections.Counter()
    for p in pages:
        ls = [l.strip() for l in p.split("\n") if l.strip()]
        for l in set(ls[:3] + ls[-2:]):
            c[re.sub(r"\d+", "9", l)] += 1
    return {k for k, v in c.items() if v >= max(3, len(pages) // 4)}


def dedent(lines):
    """Take off a page's wide left margin, so that headings start near the left edge again."""
    c = collections.Counter(len(l) - len(l.lstrip(" ")) for l in lines if len(l.strip()) > 40)
    margin = c.most_common(1)[0][0] if c else 0
    if margin <= 6:
        return lines
    return [l[min(margin, len(l) - len(l.lstrip(" "))):] for l in lines]


def read_document(path, anomalies, alone):
    """(sections, listed labels, style, chapter titles) of one PDF, or None when it has no text.
    Titles are given only when the file is the whole code (`alone`, and numbered under several chapters)."""
    pages = pdf_pages(path)
    if sum(len(p.strip()) for p in pages) < 200:
        anomalies.append(("no_text_layer", path.name, "scanned or empty: not read"))
        return None
    # Some fonts give "§" as an apostrophe ("' 9-1-2 ABANDONED MOTOR VEHICLE.").
    if sum(len(re.findall(r"(?m)^ {0,6}' \d+(?:-\d+-\d+|\.\d+)", p)) for p in pages) >= 20:
        pages = [re.sub(r"(?m)(^|\s)'(?= ?\d)", "\\1§", p) for p in pages]
    pages = [p.split("\n") for p in pages]
    # Where headings are set well in from the edge, take the margin off; only if that finds many more.
    heads = lambda ps: max(sum(1 for p in ps for l in p if st.match(l)) for st in STYLES.values())
    moved = [dedent(p) for p in pages]
    if heads(moved) > 1.5 * heads(pages):
        pages = moved
    # One file holding the whole code has sections numbered under several chapters ("2.01.003", "14-7").
    whole = alone and len({re.split(r"[.-]", m.group("num"))[0] for p in pages for l in p for st in STYLES.values()
                 for m in [st.match(l)] if m and re.search(r"\d[.-]\d", m.group("num"))}) >= 4
    kinds = [page_kind(p) for p in pages]
    # Some cities append every adopting ordinance, often scanned, after the chapter's text.
    # The code ends where the first of those begins.
    begun = False
    for n, (p, kind) in enumerate(zip(pages, kinds)):
        begun = begun or (kind == "body" and any(st.match(l) for l in p for st in STYLES.values()))
        top = [l.strip() for l in p if l.strip()][:12]
        if begun and not whole and any(re.match(r"(?:ORDINANCE\s+NO\b|AN\s+ORDINANCE\b)", l) for l in top):
            anomalies.append(("appended_ordinances", path.name, f"text from page {n + 1} of {len(pages)} on: left out"))
            pages, kinds = pages[:n], kinds[:n]
            break
    # Where the chapter prints a running header, the code ends on the last page that carries it.
    first = [next((l.strip() for l in p if l.strip()), "") for p in pages]
    after = max([n for n, k in enumerate(kinds) if k == "contents"], default=-1) + 1
    if after and not whole:
        tally = collections.Counter(first[n] for n in range(after, len(pages)) if re.search(r"[A-Z]{3}", first[n]))
        if tally and tally.most_common(1)[0][1] >= 3:
            header = tally.most_common(1)[0][0]
            end = max(n for n in range(len(pages)) if first[n] == header) + 1
            tail = sum(len(l.strip()) for p in pages[end:] for l in p)
            if tail > 400:
                anomalies.append(("after_last_running_header", path.name, f"text from page {end + 1} of {len(pages)} on: left out"))
                pages, kinds = pages[:end], kinds[:end]
    heads = running_heads(["\n".join(p) for p in pages])
    lines, listed_lines = [], []
    for lines_of_page, kind in zip(pages, kinds):
        kept = [l.rstrip() for l in lines_of_page
                if not (re.sub(r"\d+", "9", l.strip()) in heads and not any(s.match(l) for s in STYLES.values()))
                and not FOOTER.match(l)]
        listed_lines += [l for l in kept if LEADERS.search(l)]
        kept = [l for l in kept if not LEADERS.search(l)]
        if kind == "contents":
            listed_lines += kept
        elif kind == "body":
            lines += kept + [""]
    tally = {k: sum(1 for l in lines if s.match(l)) for k, s in STYLES.items()}
    style = max(tally, key=tally.get)
    if not tally[style]:
        anomalies.append(("no_section_headings", path.name, "no line reads as a section heading: not read"))
        return None
    pat = STYLES[style]

    found, i, article = [], 0, ""
    cur = None
    while i < len(lines):
        l = lines[i]
        am = ARTICLE.match(l)
        if am:
            article = am.group(1)
        m = pat.match(l)
        prev_blank = i == 0 or not lines[i - 1].strip()
        if m:
            head = m.group("head").strip()
            # A wrapped sentence that begins "Section 3.04 of this chapter" is not a heading.
            if (head and not re.match(r"[A-Z\"“\[\d(]", head)) or (not prev_blank and not re.match(r"[A-Z\[]", head)):
                m = None
        if m:
            j = i + 1
            block = [m.group("head").strip()]
            # a heading may wrap onto following lines, up to the next blank one
            while (j < len(lines) and j < i + 4 and lines[j].strip() and not pat.match(lines[j])
                   and not PARA.match(lines[j]) and not block[-1].endswith(".")):
                block.append(lines[j].strip())
                j += 1
            heading = re.sub(r"\s+", " ", " ".join(block)).strip()
            if "to" in m.re.groupindex and m.group("to"):      # "Secs. 2-41—2-60. - Reserved."
                heading = f"(through {m.group('to').rstrip('.-')}) {heading.lstrip(' .-–—')}"
            rest = ""
            cut = re.match(r"(.{3,160}?[a-z\)\]]\.)(?:\s{1,}|\s*[-–—]\s*)([A-Z(].*)$", heading)
            if len(heading) > 90 and cut:            # "Heading.  Body text runs on ..."
                heading, rest = cut.group(1), cut.group(2)
            elif len(heading) > 160:
                heading, rest = heading[:160].rsplit(" ", 1)[0], heading
            cur = {"label": m.group("num").rstrip(".-"), "heading": heading.strip(" .-–—"), "paras": 0,
                   "body": [rest] if rest else [], "article": article}
            found.append(cur)
            i = j
            continue
        if cur is not None and l.strip() and not am:
            cur["body"].append(l.strip())
            if PARA.match(l):
                cur["paras"] += 1
        i += 1

    # Where nearly every heading is numbered "2-31" or "1.01", a bare "Sec. 1." is inside an
    # exhibit printed in a section (a board's bylaws, a form), not a section of the code.
    compound = [s for s in found if re.search(r"\d[.-]\d", s["label"])]
    if found and len(compound) >= 0.6 * len(found):
        kept = []
        for s in found:
            if re.search(r"\d[.-]\d", s["label"]):
                kept.append(s)
            elif kept:
                kept[-1]["body"] += [f"{s['label']}. {s['heading']}."] + s["body"]
                kept[-1]["paras"] += s["paras"]
        found = kept

    listed = []
    for l in listed_lines:
        m = pat.match(l.lstrip())
        if m and m.group("num").rstrip(".-") not in listed:
            listed.append(m.group("num").rstrip(".-"))

    # Without contents pages a code may still open with a list of its sections: a label met twice,
    # once with next to no text under it, is a list entry and then the section.
    by = collections.defaultdict(list)
    for k, s in enumerate(found):
        # "86-31" is one number in the whole document; a bare "3" restarts under each article
        by[s["label"] if re.search(r"\d[.-]\d", s["label"]) else (s["article"], s["label"])].append(k)
    drop = set()
    for ks in by.values():
        if len(ks) > 1:
            sizes = [sum(map(len, found[k]["body"])) for k in ks]
            if max(sizes) <= 80:                     # "Reserved" in the list and again in its place
                drop.update(ks[:-1])
            else:
                drop.update(k for k, n in zip(ks, sizes) if n <= max(100, max(sizes) // 20) and max(sizes) >= 2 * n)
                # a two-column list without leaders: the entry's "text" is the next entries' numbers
                drop.update(k for k, n in zip(ks, sizes) if n < 300 and max(sizes) >= 1.5 * n
                            and any(re.match(r"(?:§|Sec\.)\s*\d", t) for t in found[k]["body"]))
    for k in sorted(drop):
        if found[k]["label"] not in listed:
            listed.append(found[k]["label"])
    found = [s for k, s in enumerate(found) if k not in drop]
    for s in found:
        s["text"] = join(s.pop("body"))
    titles = {}
    for p in pages:
        for l in p:
            m = CHAPTER.search(l.strip())
            if m:
                titles.setdefault(int(m.group(1)), collections.Counter())[m.group("title").strip(" .-").lower()] += 1
    titles = {n: " ".join(w.capitalize() if w not in ("of", "and", "the", "to", "for") else w
                          for w in c.most_common(1)[0][0].split()) for n, c in titles.items()}
    return found, listed, style, (titles if whole else None)


def join(lines):
    """Printed lines as running text, undoing end-of-line hyphenation."""
    out = []
    for line in lines:
        line = re.sub(r"\s+", " ", line).strip()
        if out and line[:1].islower() and re.search(r"[a-z]-$", out[-1][-2:]):
            out[-1] = out[-1][:-1] + line
        else:
            out.append(line)
    return " ".join(out)


# ---------------------------------------------------------------- jurisdictions

def chapter_name(stem):
    s = re.sub(r"(?i)[-_ ]+chapter$|^(?:chapter|ch\.?|chap)[-_. ]*(?=\d)|^chapter[-_ ]+", "", stem)
    s = re.sub(r"(?<=[A-Za-z])[-_ ]+\d{6,8}$", "", s)          # a revision date in the file name
    return " ".join(w.capitalize() if w.lower() not in ("of", "and", "the", "to", "for") else w.lower()
                    for w in re.split(r"[-_ ]+", s) if w)


def chapters_of(path, anomalies, alone):
    got = read_document(path, anomalies, alone)
    if got is None:
        return []
    sections, listed, style, titles = got
    if titles is not None:
        return split_whole(path, sections, listed, titles, anomalies)
    name = chapter_name(path.stem)
    arts = [s["article"] for s in sections]
    labels = [s["label"] for s in sections]
    # A document whose section numbers restart under each article (charters) is split by article.
    if len(set(labels)) < len(labels) * 0.7 and len(set(arts)) > 2 and all("." not in x and "-" not in x for x in labels):
        out = []
        for art in dict.fromkeys(arts):
            out.append({"id": f"{name} {art}".strip(), "title": f"{name}, Article {art}", "file": path.name,
                        "sections": [s for s in sections if s["article"] == art], "listed": []})
        return out
    for a, b in zip(sections, sections[1:]):
        x, y = [[int(n) for n in re.findall(r"\d+", s["label"])] for s in (a, b)]
        if y < x:
            anomalies.append(("out_of_order", path.name, f"{b['label']} follows {a['label']}"))
    return [{"id": name, "title": name, "file": path.name, "sections": sections, "listed": listed}]


def split_whole(path, sections, listed, titles, anomalies):
    """A whole code in one file, cut into chapters by the first part of each section's number."""
    by, want = collections.defaultdict(list), collections.defaultdict(list)
    for s in sections:
        m = re.match(r"(\d+)[A-Z]?[.-]", s["label"])
        if m:
            by[int(m.group(1))].append(s)
        else:
            anomalies.append(("unnumbered_section", path.name, f"{s['label']} {s['heading'][:60]}: no chapter in its number, left out"))
    for label in listed:
        m = re.match(r"(\d+)[A-Z]?[.-]", label)
        if m:
            want[int(m.group(1))].append(label)
    out = []
    for n in sorted(by):
        for a, b in zip(by[n], by[n][1:]):
            x, y = [[int(v) for v in re.findall(r"\d+", s["label"])] for s in (a, b)]
            if y < x:
                anomalies.append(("out_of_order", path.name, f"{b['label']} follows {a['label']}"))
        out.append({"id": str(n), "title": f"Chapter {n}" + (f": {titles[n]}" if n in titles else ""),
                    "file": path.name, "sections": by[n], "listed": want[n]})
    return out


def read(root, ident):
    js = {j["id"]: j for j in read_csv(root / "local/jurisdictions.csv")}
    j = js[ident]
    man = json.loads((root / "local/manifests" / f"{ident}.json").read_text())
    anomalies, chapters = [], []
    for e in man["files"]:
        path = root / e["file"]
        if path.suffix.lower() != ".pdf":
            continue
        # Ordinances posted beside the code because they are not yet codified are not part of it.
        if re.search(r"(?i)[-_ ]ord(?:inance)?[-._ ]+\d{2}-\d{3}", path.stem):
            anomalies.append(("not_yet_codified", path.name, "posted as an ordinance not yet in the chapter: left out"))
            continue
        chapters += chapters_of(path, anomalies, sum(f["file"].lower().endswith(".pdf") for f in man["files"]) == 1)
    ids = collections.Counter(c["id"] for c in chapters)
    seen = collections.Counter()
    for c in chapters:
        if ids[c["id"]] > 1:
            seen[c["id"]] += 1
            c["id"] = f"{c['id']} ({seen[c['id']]})"
    kind = "County" if j["kind"] == "county" else j["kind"].title()
    title = j["name"] if j["kind"] == "county" else f"{kind} of {j['name']}"
    code = {"id": ident, "lean_name": j["lean_name"], "title": f"{title}: code as posted in PDF",
            "tool": "tools/local_pdf.py", "chapters": chapters}
    if not chapters:
        print(f"{ident}: nothing readable")
        return None
    counts = local_lean.write(root, code, anomalies)
    print(ident, json.dumps(counts))
    return counts


def main():
    root = pathlib.Path(sys.argv[1]).resolve()
    ids = sys.argv[2:]
    if ids == ["--all"]:
        ids = [r["id"] for r in read_csv(root / "local/sources.csv")
               if r.get("lean", "").startswith("TxLaw/Local/") and (root / "local/manifests" / f"{r['id']}.json").exists()]
    for ident in ids:
        read(root, ident)


if __name__ == "__main__":
    main()
