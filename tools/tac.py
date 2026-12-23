#!/usr/bin/env python3
"""Store Texas Administrative Code document-request zips and split them into rules.

    python3 -I tools/tac.py <project root> [--move] [zip or folder ...]

The TAC comes from the Secretary of State's document request form
(texas-sos.appianportalsgov.com/rules-and-meetings?interface=TAC_DOC_REQUEST): pick an
effective date, a title, part and chapter, file type TXT, and an email address; the SOS
emails a link to a zip, TxReg_DR<n>.zip, holding TxReg_DR<n>.txt (the rules) and a PDF
for each figure the rules carry; a chapter with no figures may come as the bare
TxReg_DR<n>.txt. The portal refuses scripts, so the zips are fetched by
hand and given to this tool.

Each zip or text file named (or each TxReg_DR*.zip and TxReg_DR*.txt in a folder named)
is checked; a zip is copied to data/raw/tac/zips/ and unpacked to data/raw/tac/DR<n>/, a
bare text file is copied to data/raw/tac/DR<n>/. Then every .txt under
data/raw/tac/ is split and these are rewritten from scratch:

    data/raw/tac/manifest.csv              one row per file in the zips
    data/derived/text/TAC-<title>.jsonl    one line per rule: label, chapter, file, heading, text,
                                           title, part, subchapter, division, effective, source
                                           ("sos", or "lii" for rules only data/raw/tac-lii has),
                                           notes (LII's source notes)
    results/tac.json                       rules per title and chapter; statute and TAC
                                           citations in the rules, and those that name
                                           nothing in the corpus
    data/raw/tac/index/chapters.csv        its on_disk column, if the file is there, and
    data/raw/tac/index/to-request.txt      the chapters still to request

Rerunning with no zips just re-splits what is on disk. A zip already stored is skipped.
With --move, each file given is moved to the Trash (~/.Trash) once its stored copy
is checked to be byte-identical, so the Downloads folder does not fill up.
"""
import collections
import csv
import hashlib
import json
import pathlib
import re
import shutil
import sys
import zipfile

MAX_MEMBER = 200 * 1024 * 1024
# the rules are .txt; figures come as PDF, or as old Word-made HTML and the like. Figures
# are stored as they come and never opened or rendered here.
MEMBER_OK = re.compile(r"^[A-Za-z0-9][A-Za-z0-9_.-]*\.(txt|pdf|html?|rtf|docx?|xlsx?|wpd|gif|jpe?g|png|tiff?)$", re.I)

EFFECTIVE = re.compile(r"^TEXAS ADMINISTRATIVE CODE: As in effect on (\d\d/\d\d/\d{4})")
LEVEL = re.compile(r"^(TITLE|PART|CHAPTER|SUBCHAPTER|DIVISION)\s+([0-9A-Z]+)\.\s+(.*\S)\s*$")
RULE = re.compile(r"^§(\d+[A-Z]?)\.(\d+[A-Za-z]?)\.?\s*(.*\S)?\s*$")


def sha256(path):
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for block in iter(lambda: f.read(1 << 20), b""):
            h.update(block)
    return h.hexdigest()


def store_txt(tpath, raw):
    """Check a bare TxReg_DR<n>.txt and copy it into data/raw/tac/DR<n>/. Returns a note."""
    m = re.fullmatch(r"TxReg_(DR\d+)\.txt", tpath.name)
    if not m:
        return f"skipped {tpath.name}: not a TxReg_DR<n>.txt"
    dest = raw / m.group(1) / tpath.name
    if dest.exists() and sha256(dest) == sha256(tpath):
        return f"already stored {tpath.name}"
    if tpath.stat().st_size > MAX_MEMBER:
        return f"refused {tpath.name}: {tpath.stat().st_size} bytes"
    try:
        head = tpath.read_text(encoding="utf-8-sig")[:200]
    except UnicodeDecodeError:
        return f"refused {tpath.name}: not UTF-8 text"
    if not EFFECTIVE.match(head):
        return f"refused {tpath.name}: does not start with the TAC header"
    dest.parent.mkdir(parents=True, exist_ok=True)
    shutil.copyfile(tpath, dest)
    return f"stored {tpath.name} -> {dest.relative_to(raw.parent.parent.parent)}"


def store(zpath, raw):
    """Check a zip, copy it into data/raw/tac/zips/ and unpack it. Returns a note."""
    zpath = pathlib.Path(zpath)
    if zpath.suffix.lower() == ".txt":
        return store_txt(zpath, raw)
    m = re.fullmatch(r"TxReg_(DR\d+)\.zip", zpath.name)
    if not m:
        return f"skipped {zpath.name}: not a TxReg_DR<n>.zip"
    dest = raw / m.group(1)
    kept = raw / "zips" / zpath.name
    if kept.exists() and sha256(kept) == sha256(zpath) and dest.is_dir():
        return f"already stored {zpath.name}"
    with zipfile.ZipFile(zpath) as z:
        infos = z.infolist()
        for i in infos:
            # flat names only: no folders, no "..", no absolute paths, no links
            if not MEMBER_OK.match(i.filename) or i.is_dir() or i.file_size > MAX_MEMBER:
                return f"refused {zpath.name}: unexpected member {i.filename!r} ({i.file_size} bytes)"
            if (i.external_attr >> 16) & 0o170000 == 0o120000:
                return f"refused {zpath.name}: {i.filename!r} is a link"
        (raw / "zips").mkdir(parents=True, exist_ok=True)
        shutil.copyfile(zpath, kept)
        if dest.exists():
            shutil.rmtree(dest)
        dest.mkdir(parents=True)
        for i in infos:
            with z.open(i) as src, open(dest / i.filename, "wb") as out:
                shutil.copyfileobj(src, out)
    return f"stored {zpath.name} -> {dest.relative_to(raw.parent.parent.parent)}"


def split(txt, rel):
    """Rules in one document-request text file, in order."""
    rules, cur = [], None
    where = {"TITLE": "", "PART": "", "CHAPTER": "", "SUBCHAPTER": "", "DIVISION": ""}
    effective = ""
    for line in txt.read_text(encoding="utf-8-sig").splitlines():
        s = line.strip()
        e = EFFECTIVE.match(s)
        if e:
            effective = e.group(1)
            continue
        lv = LEVEL.match(s)
        if lv:
            kind = lv.group(1)
            where[kind] = lv.group(2)
            # a new level clears the ones under it
            below = ["TITLE", "PART", "CHAPTER", "SUBCHAPTER", "DIVISION"]
            for k in below[below.index(kind) + 1:]:
                where[k] = ""
            cur = None
            continue
        r = RULE.match(s)
        if r:
            heading = (r.group(3) or "").rstrip(".")
            cur = {"label": f"{r.group(1)}.{r.group(2)}", "chapter": r.group(1), "file": rel,
                   "heading": heading, "lines": [], "title": where["TITLE"], "part": where["PART"],
                   "subchapter": where["SUBCHAPTER"], "division": where["DIVISION"], "effective": effective}
            if where["CHAPTER"] and where["CHAPTER"] != r.group(1):
                cur["chapter_header"] = where["CHAPTER"]
            rules.append(cur)
            continue
        if cur is not None and s:
            cur["lines"].append(s)
    for r in rules:
        r["text"] = "\n".join(r.pop("lines"))
    return rules


CODES = {
    "Agriculture Code": "AG", "Alcoholic Beverage Code": "AL", "Business and Commerce Code": "BC",
    "Business & Commerce Code": "BC", "Business Organizations Code": "BO",
    "Civil Practice and Remedies Code": "CP", "Code of Criminal Procedure": "CR", "Education Code": "ED",
    "Election Code": "EL", "Estates Code": "ES", "Family Code": "FA", "Finance Code": "FI",
    "Government Code": "GV", "Health and Safety Code": "HS", "Health & Safety Code": "HS",
    "Human Resources Code": "HR", "Insurance Code": "IN", "Labor Code": "LA",
    "Local Government Code": "LG", "Natural Resources Code": "NR", "Occupations Code": "OC",
    "Parks and Wildlife Code": "PW", "Penal Code": "PE", "Property Code": "PR",
    "Special District Local Laws Code": "SD", "Tax Code": "TX", "Transportation Code": "TN",
    "Utilities Code": "UT", "Water Code": "WA",
}
CODE_NAMES = "|".join(sorted((re.escape(k) for k in CODES), key=len, reverse=True))
NUM = r"(\d+[A-Z]?(?:\.\d+[A-Z]?)?)"
# "Section 109.005, Local Government Code", "Chapter 391, Texas Local Government Code"
STATUTE_BEFORE = re.compile(
    r"(?:Sections?|§§?|Chapters?)\s+" + NUM + r"(?:\([^)]{1,8}\))*,?\s+(?:of the\s+)?(?:Texas\s+)?(" + CODE_NAMES + ")")
# "Texas Government Code 772", "Government Code, §411.087", "Occupations Code, Chapter 1701"
STATUTE_AFTER = re.compile(
    r"(?:Texas\s+)?(" + CODE_NAMES + r"),?\s+(?:(?:Sections?|§§?|Chapters?)\s*)?" + NUM + r"(?![\d.])"
    # not "..., Section 670 of the Texas Probate Code": that number belongs to the code after it
    r"(?!(?:\([^)]{1,8}\))*,?\s+of\s+(?:the\s+)?(?:Texas\s+)?[A-Z])")
# "§3.9406(b) of this chapter", "§5.4 of this title"; other titles are cited "1 TAC §3.1"
TAC_LOCAL = re.compile(r"§\s*(\d+[A-Z]?\.\d+[A-Za-z]?)(?:\([^)]{1,8}\))*\s+of\s+this\s+(chapter|title)")
TAC_FULL = re.compile(r"(\d{1,2})\s+TAC\s+§\s*(\d+[A-Z]?\.\d+[A-Za-z]?)")


def statute_index(text_dir):
    sec, chap = set(), set()
    for code in set(CODES.values()):
        f = text_dir / f"{code}.jsonl"
        if not f.exists():
            continue
        for line in open(f):
            r = json.loads(line)
            sec.add((code, r["label"].upper()))
            chap.add((code, r["chapter"].upper()))
    return sec, chap


def stored_copy(src, raw):
    m = re.fullmatch(r"TxReg_(DR\d+)\.(zip|txt)", src.name)
    if not m:
        return None
    return raw / "zips" / src.name if m.group(2) == "zip" else raw / m.group(1) / src.name


def trash(src, raw):
    """Move a source file to the Trash if its stored copy is identical. Returns a note or None."""
    kept = stored_copy(src, raw)
    if kept is None or not kept.exists() or sha256(kept) != sha256(src):
        return f"kept {src.name}: no identical stored copy"
    bin_ = pathlib.Path.home() / ".Trash"
    target = bin_ / src.name
    n = 1
    while target.exists():
        target = bin_ / f"{src.stem} {n}{src.suffix}"
        n += 1
    shutil.move(str(src), str(target))
    return None


def checklist(raw, report):
    """Mark index/chapters.csv with what is on disk and write index/to-request.txt.

    index/chapters.csv is every chapter of every title, read from the TAC viewer's part
    pages (title, part, agency, chapter). to-request.txt lists the chapters not yet on
    disk, one per line, for whoever submits the document requests.
    """
    index = raw / "index" / "chapters.csv"
    if not index.exists():
        return
    have = {(t, c) for t, v in report.items() if t != "citation_faults" for c in v["chapters_on_disk"]}
    rows = list(csv.DictReader(open(index)))
    for r in rows:
        r["on_disk"] = "yes" if (r["title"], r["chapter"]) in have else "no"
    with open(index, "w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=list(rows[0]))
        w.writeheader()
        w.writerows(rows)
    todo = [r for r in rows if r["on_disk"] == "no"]
    with open(raw / "index" / "to-request.txt", "w") as f:
        f.write(f"# {len(todo)} of {len(rows)} TAC chapters still to request (effective date: today, file type TXT)\n")
        for r in todo:
            f.write(f"Title {r['title']} / Part {r['part']} ({r['agency']}) / Chapter {r['chapter']}\n")
    extra = sorted(have - {(r["title"], r["chapter"]) for r in rows})
    print(f"{len(rows) - len(todo)} of {len(rows)} chapters on disk; {len(todo)} listed in data/raw/tac/index/to-request.txt"
          + (f"; on disk but not in the index: {extra}" if extra else ""))


def main(root, args):
    move = "--move" in args
    args = [a for a in args if a != "--move"]
    raw = root / "data" / "raw" / "tac"
    text_dir = root / "data" / "derived" / "text"
    raw.mkdir(parents=True, exist_ok=True)
    zips = []
    for a in args:
        p = pathlib.Path(a).expanduser()
        zips.extend(sorted(p.glob("TxReg_DR*.zip")) + sorted(p.glob("TxReg_DR*.txt")) if p.is_dir() else [p])
    trashed = 0
    for z in zips:
        print(store(z, raw))
        if move:
            note = trash(pathlib.Path(z), raw)
            if note:
                print(note)
            else:
                trashed += 1
    if move:
        print(trashed, "originals moved to the Trash; their copies are under data/raw/tac/")

    # manifest: every file of every stored zip
    rows, by_title, seen = [], collections.defaultdict(dict), {}
    for d in sorted(raw.glob("DR*"), key=lambda d: int(d.name[2:]) if d.name[2:].isdigit() else 0):
        dr = d.name
        z = raw / "zips" / f"TxReg_{dr}.zip"
        zname, zsha = (z.name, sha256(z)) if z.exists() else ("", "")
        for member in sorted(d.iterdir()):
            row = {"zip": zname, "zip_sha256": zsha, "file": f"{dr}/{member.name}",
                   "bytes": member.stat().st_size, "sha256": sha256(member),
                   "effective": "", "title": "", "chapters": "", "rules": ""}
            if member.suffix.lower() == ".txt":
                rules = split(member, row["file"])
                row["effective"] = ";".join(sorted({r["effective"] for r in rules}))
                row["title"] = ";".join(sorted({r["title"] for r in rules}, key=str))
                row["chapters"] = ";".join(sorted({r["chapter"] for r in rules}, key=lambda c: (len(c), c)))
                row["rules"] = len(rules)
                for r in rules:
                    key = (r["chapter"], r["label"])
                    old = by_title[r["title"]].get(key)
                    # the same rule from two requests: keep the later effective date, then the longer text
                    if old is None or (old["effective"][-4:] + old["effective"], len(old["text"])) < \
                            (r["effective"][-4:] + r["effective"], len(r["text"])):
                        by_title[r["title"]][key] = r
                    seen[(r["title"], r["label"])] = True
            rows.append(row)
    with open(raw / "manifest.csv", "w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=list(rows[0]) if rows else ["zip"])
        w.writeheader()
        w.writerows(rows)
    for rules in by_title.values():
        for r in rules.values():
            r["source"], r["notes"] = "sos", ""

    # rules from Cornell LII (tools/fetch_tac_lii.py), for rules no SOS request holds
    lii = root / "data" / "raw" / "tac-lii" / "rules.jsonl"
    if lii.exists():
        for line in open(lii):
            r = json.loads(line)
            key = (r["chapter"], r["label"])
            if key in by_title[r["title"]]:
                continue
            by_title[r["title"]][key] = {**r, "file": r["url"], "effective": "", "source": "lii"}
            seen[(r["title"], r["label"])] = True

    def order(label):
        return tuple((int(re.match(r"\d+", p).group()), p) for p in label.split("."))

    text_dir.mkdir(parents=True, exist_ok=True)
    for old in text_dir.glob("TAC-*.jsonl"):
        if old.stem[4:] not in by_title:
            old.unlink()
    for title, rules in by_title.items():
        with open(text_dir / f"TAC-{title}.jsonl", "w") as f:
            for (_, label), r in sorted(rules.items(), key=lambda kv: order(kv[0][1])):
                f.write(json.dumps({k: r[k] for k in ("label", "chapter", "file", "heading", "text",
                                                       "title", "part", "subchapter", "division",
                                                       "effective", "source", "notes")}) + "\n")

    # citations
    sec, chap = statute_index(text_dir)
    report = collections.OrderedDict()
    faults = []
    for title in sorted(by_title, key=lambda t: int(t)):
        rules = by_title[title]
        c = collections.Counter(rules=len(rules), chapters=len({k[0] for k in rules}),
                                rules_from_lii=sum(r["source"] == "lii" for r in rules.values()))
        for (_, label), r in rules.items():
            flat = " ".join(r["text"].split())
            # "Government Code Chapter 552, Texas Human Resources Code §40.005": the 552 belongs
            # to the code before it, so a number the code-first pattern claims is not also
            # read as belonging to the code after it
            after = list(STATUTE_AFTER.finditer(flat))
            claimed = {m.span(2) for m in after}
            hits = [(m.group(1), m.group(2)) for m in STATUTE_BEFORE.finditer(flat) if m.span(1) not in claimed]
            hits += [(m.group(2), m.group(1)) for m in after]
            for num, name in dict.fromkeys(hits):
                code = CODES[name]
                c["statute_citations"] += 1
                if (code, num.upper()) in sec or (code, num.upper()) in chap:
                    c["statute_resolved"] += 1
                else:
                    faults.append({"kind": "statute", "rule": f"{title} TAC §{label}", "code": code, "target": num})
            targets = [(title, t) for t, _ in TAC_LOCAL.findall(flat)] + TAC_FULL.findall(flat)
            for t_title, t_label in dict.fromkeys(targets):
                c["tac_citations"] += 1
                if (t_title, t_label) in seen:
                    c["tac_resolved"] += 1
                elif t_title in by_title and t_label.split(".")[0] in {k[0] for k in by_title[t_title]}:
                    # the chapter is on disk and the rule is not in it
                    faults.append({"kind": "tac", "rule": f"{title} TAC §{label}", "target": f"{t_title} TAC §{t_label}"})
                else:
                    c["tac_elsewhere"] += 1  # a chapter not yet requested
        report[title] = {"chapters_on_disk": sorted({k[0] for k in rules}, key=lambda x: (len(x), x)), **c}
    report["citation_faults"] = faults
    (root / "results").mkdir(exist_ok=True)
    (root / "results" / "tac.json").write_text(json.dumps(report, indent=2) + "\n")
    checklist(raw, report)
    print(json.dumps({k: v for k, v in report.items() if k != "citation_faults"}, indent=2))
    print(len(faults), "citations that name no statute section or chapter, or no TAC rule in a chapter on disk")


if __name__ == "__main__":
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    main(pathlib.Path(sys.argv[1]).resolve(), sys.argv[2:])
