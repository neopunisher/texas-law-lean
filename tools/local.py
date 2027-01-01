#!/usr/bin/env python3
"""Every county and incorporated city, town and village in Texas, and how far each one's
local law has come into this project.

    python3 -I tools/local.py fetch-census .   # the Census Bureau's list, into data/raw/census/
    python3 -I tools/local.py build .          # local/jurisdictions.csv and results/local/counts.json
    python3 -I tools/local.py show . <id>      # one jurisdiction: what is known and the next step
    python3 -I tools/local.py next . [stage]   # the largest jurisdictions waiting at a stage
    python3 -I tools/local.py add . <id> <file>... --url <url> --edition "<supplement>" [--publisher P] [--in-place]
                                               # record a code you saved by hand (copies it into
                                               # data/raw/local/<id>/, or with --in-place leaves it
                                               # where it is; writes local/manifests/<id>.json)

The list comes from the Census Bureau's 2024 city and town population estimates for Texas
(sub-est2024_48.csv): 254 counties and every incorporated place, each with its 2024
population and the counties it lies in. `build` works without that file too: it then keeps
the census columns already in local/jurisdictions.csv and recomputes only the stages.

What people add by hand lives in two places, both committed:
  local/sources.csv        one row per jurisdiction whose code has been found: publisher,
                           URL, edition, and once it is in Lean, the folders that hold it
  local/manifests/<id>.json  one per saved copy: each file's name, size and SHA-256, the URL
                           it came from, the edition, and the day it was saved
The saved files themselves stay in data/raw/local/<id>/, which git ignores, like every other
download here.

A stage is computed, never typed:
  listed   in the Census list, nothing more
  located  local/sources.csv gives the URL of its code (or says it has none)
  saved    a manifest records a copy someone saved
  parsed   its `lean` folder holds Lean data of the code's structure
  checked  that folder has a Check.lean: the kernel checks the code's references
  rules    its `rules` folder holds rules blocks
"""
import csv
import hashlib
import json
import re
import shutil
import sys
import unicodedata
import urllib.request
from collections import Counter, defaultdict
from datetime import date
from pathlib import Path

CENSUS_URL = "https://www2.census.gov/programs-surveys/popest/datasets/2020-2024/cities/totals/sub-est2024_48.csv"
CENSUS_FILE = "data/raw/census/sub-est2024_48.csv"
UA = "texas-law-research (+https://cartercole.net/bot)"

STAGES = ["listed", "located", "saved", "parsed", "checked", "rules"]
STAGE_TEXT = {
    "listed": "Listed: nobody has yet recorded where its code is published",
    "located": "Located: the code's URL is known; nobody has saved a copy yet",
    "saved": "Saved: a copy is recorded; it is not in Lean yet",
    "parsed": "Parsed: its structure is Lean data",
    "checked": "Checked: the kernel checks its cross-references",
    "rules": "Rules: rules blocks model what it says",
}

# Where Texas cities and counties publish their codes. `claude` says whether the host's
# robots.txt lets Claude in (read 2026-12-12). Where it does not, an agent may find the URL
# through a web search but must not open the pages: a person saves the copy in a browser.
# Read again 2026-12-23: franklinlegal.net now redirects to generalcode.com, whose robots.txt
# disallows ClaudeBot, and codepublishing.com refuses the request for its robots.txt, which
# this project treats as closed.
PUBLISHERS = {
    "municode": {"name": "Municode (CivicPlus)", "home": "https://library.municode.com/tx", "claude": False,
                 "save": 'Open the code, choose "Download Publication PDF" (top right of the code page) '
                         "and save the PDF. The link Municode issues expires after an hour."},
    "amlegal": {"name": "American Legal Publishing", "home": "https://codelibrary.amlegal.com/regions/tx", "claude": False,
                "save": 'Open the code and use "Export" or "Download" for the whole code (Word or PDF), or print each '
                        "title to PDF. Save every file."},
    "ecode360": {"name": "eCode360 (General Code)", "home": "https://ecode360.com/", "claude": False,
                 "save": 'Open the code and use "Download" (or print each chapter to PDF). Save every file.'},
    "franklin": {"name": "Franklin Legal Publishing", "home": "https://www.franklinlegal.net/", "claude": False,
                 "save": "Save each chapter page (File > Save Page As, complete page) or print it to PDF."},
    "municipalcodeonline": {"name": "municipalcodeonline.com", "home": "https://www.municipalcodeonline.com/", "claude": True,
                            "save": "The site serves chapter text only to a browser. Open each chapter and save the "
                                    "rendered page, as README.md says for Harris County."},
    "codepublishing": {"name": "Code Publishing Company", "home": "https://www.codepublishing.com/", "claude": False,
                       "save": "Save each chapter page, or the whole-code PDF where the site offers one."},
    "own-site": {"name": "The jurisdiction's own website", "home": "", "claude": None,
                 "save": "Save the PDF or pages the site offers. Check its robots.txt before an agent fetches anything."},
    "none": {"name": "No codified ordinances found", "home": "", "claude": None,
             "save": "Nothing to save. Say in notes what you checked (the city or county site, the clerk)."},
    "other": {"name": "Another publisher", "home": "", "claude": None,
              "save": "Say in notes what the publisher is and how its code can be saved."},
}

# Each vendor's saved copy has its own layout, so each needs its own parser: one per vendor, made
# general, rather than one per city. `input` is what a person saves; `start` the code that already
# reads one jurisdiction from that vendor; `status` how far a general parser has come. The work item
# for each is tool-<key>-parser on the site. own-site codes are read one site at a time.
PARSERS = {
    "municode": {"input": "the publication PDF (two-column looseleaf print, one file for the whole code)",
                 "start": "tools/houston_text.py, tools/houston.py, tools/houston_defs.py (Houston)",
                 "status": "Houston only: the reader rebuilds two-column order from pdftotext -tsv word positions; "
                           "the heading patterns, chapter list and misprint repairs are Houston's"},
    "amlegal": {"input": "the whole-code export (Word or PDF), or one PDF per title",
                "start": "",
                "status": "none: no American Legal code has been saved yet"},
    "ecode360": {"input": "the downloaded code or one PDF per chapter",
                 "start": "",
                 "status": "none: no eCode360 code has been saved yet"},
    "municipalcodeonline": {"input": "one saved HTML page per chapter (document.body.innerHTML)",
                            "start": "tools/harris.py (Harris County)",
                            "status": "Harris County only: provisions are found by the site's anchor names, "
                                      "chapter by chapter"},
    "franklin": {"input": "one saved page or PDF per chapter", "start": "", "status": "none: no Franklin Legal code has been saved"},
    "codepublishing": {"input": "one saved page per chapter, or the whole-code PDF", "start": "",
                       "status": "none: none located yet"},
    "own-site": {"input": "whatever the site posts, most usefully one PDF per chapter",
                 "start": "tools/local_pdf.py (Arlington, Dallas County, Travis County)",
                 "status": "a general reader of PDF codes with a text layer; scanned PDFs and Word files are not read"},
}

SOURCE_FIELDS = ["id", "publisher", "url", "title", "edition", "lean", "rules", "notes"]
FIELDS = ["id", "kind", "name", "census_name", "geoid", "counties", "population_2024", "lean_name",
          "stage", "publisher", "url", "edition", "saved", "lean", "rules", "notes"]


def slug(s):
    s = unicodedata.normalize("NFKD", s).encode("ascii", "ignore").decode()
    return re.sub(r"[^a-z0-9]+", "-", s.lower()).strip("-")


def camel(s):
    s = unicodedata.normalize("NFKD", s).encode("ascii", "ignore").decode()
    return "".join(w[:1].upper() + w[1:] for w in re.split(r"[^A-Za-z0-9]+", s) if w)


def read_csv(path):
    if not path.exists():
        return []
    with open(path, newline="", encoding="utf-8") as f:
        return list(csv.DictReader(f))


def write_csv(path, fields, rows):
    path.parent.mkdir(parents=True, exist_ok=True)
    with open(path, "w", newline="", encoding="utf-8") as f:
        w = csv.DictWriter(f, fieldnames=fields, lineterminator="\n")
        w.writeheader()
        for r in rows:
            w.writerow({k: r.get(k, "") for k in fields})


# ---------------------------------------------------------------- the census list

def from_census(path):
    """254 counties and every incorporated place, with the counties each place lies in."""
    with open(path, newline="", encoding="latin-1") as f:
        rows = list(csv.DictReader(f))
    county_name = {r["COUNTY"]: r["NAME"] for r in rows if r["SUMLEV"] == "050"}
    parts = defaultdict(list)  # place code -> [(population of the part, county name)]
    for r in rows:
        if r["SUMLEV"] == "157" and r["PLACE"] != "99990":
            parts[r["PLACE"]].append((int(r["POPESTIMATE2024"]), county_name[r["COUNTY"]]))
    out = []
    for r in rows:
        if r["SUMLEV"] == "050":
            name = r["NAME"]
            out.append({"kind": "county", "name": name, "census_name": name, "geoid": "48" + r["COUNTY"],
                        "counties": name, "population_2024": int(r["POPESTIMATE2024"]),
                        "base": name.removesuffix(" County")})
        elif r["SUMLEV"] == "162":
            census = r["NAME"]
            base, kind = census.rsplit(" ", 1)
            # The county holding most of its people first.
            cs = [c for _, c in sorted(parts[r["PLACE"]], key=lambda x: (-x[0], x[1]))]
            out.append({"kind": kind, "name": base, "census_name": census, "geoid": "48" + r["PLACE"],
                        "counties": "; ".join(cs), "population_2024": int(r["POPESTIMATE2024"]), "base": base})
    # Ids: "harris-county", "houston-city", "oak-ridge-town-cooke" when two places share a name.
    seen = Counter(slug(x["base"]) + "-" + x["kind"] for x in out)
    lean_seen = Counter(camel(x["base"]) + ("County" if x["kind"] == "county" else "") for x in out)
    for x in out:
        first_county = x["counties"].split(";")[0].removesuffix(" County").strip()
        x["id"] = slug(x["base"]) + "-" + x["kind"]
        x["lean_name"] = camel(x["base"]) + ("County" if x["kind"] == "county" else "")
        if seen[x["id"]] > 1:
            x["id"] += "-" + slug(first_county)
        if lean_seen[x["lean_name"]] > 1:
            x["lean_name"] += camel(first_county)
        del x["base"]
    ids = Counter(x["id"] for x in out)
    assert all(v == 1 for v in ids.values()), [k for k, v in ids.items() if v > 1]
    return out


def fetch_census(root):
    dst = root / CENSUS_FILE
    dst.parent.mkdir(parents=True, exist_ok=True)
    req = urllib.request.Request(CENSUS_URL, headers={"User-Agent": UA})
    with urllib.request.urlopen(req, timeout=60) as r:
        dst.write_bytes(r.read())
    print(f"{dst.relative_to(root)}: {dst.stat().st_size:,} bytes from {CENSUS_URL}")


# ---------------------------------------------------------------- stages

def has_lean(root, folder):
    p = root / folder if folder else None
    return bool(p and p.is_dir() and any(p.rglob("*.lean")))


def stage_of(root, j, src, manifest):
    if src.get("rules") and has_lean(root, src["rules"]):
        return "rules"
    if src.get("lean") and (root / src["lean"] / "Check.lean").exists():
        return "checked"
    if src.get("lean") and has_lean(root, src["lean"]):
        return "parsed"
    if manifest:
        return "saved"
    if src.get("url") or src.get("publisher") == "none":
        return "located"
    return "listed"


def build(root):
    base = root / "local"
    cpath = root / CENSUS_FILE
    if cpath.exists():
        js = from_census(cpath)
    else:
        js = read_csv(base / "jurisdictions.csv")
        if not js:
            sys.exit(f"no {CENSUS_FILE} and no local/jurisdictions.csv: run fetch-census first")
        for j in js:
            j["population_2024"] = int(j["population_2024"])
    sources = {r["id"]: r for r in read_csv(base / "sources.csv")}
    known = {j["id"] for j in js}
    unknown = sorted(set(sources) - known)
    if unknown:
        sys.exit(f"local/sources.csv names ids not in the list: {', '.join(unknown)}")
    for r in sources.values():
        if r.get("publisher") and r["publisher"] not in PUBLISHERS:
            sys.exit(f"local/sources.csv: {r['id']}: unknown publisher {r['publisher']!r} "
                     f"(use one of {', '.join(PUBLISHERS)})")
    mdir = base / "manifests"
    manifests = {p.stem: json.load(open(p)) for p in mdir.glob("*.json")} if mdir.exists() else {}
    for j in js:
        src = sources.get(j["id"], {})
        man = manifests.get(j["id"])
        for k in ("publisher", "url", "edition", "lean", "rules", "notes"):
            j[k] = src.get(k, "")
        if man and not j["edition"]:
            j["edition"] = man.get("edition", "")
        j["saved"] = man.get("saved", "") if man else ""
        j["stage"] = stage_of(root, j, src, man)
    js.sort(key=lambda j: (j["kind"] != "county", j["name"].lower(), j["id"]))
    write_csv(base / "jurisdictions.csv", FIELDS, js)
    if not (base / "sources.csv").exists():
        write_csv(base / "sources.csv", SOURCE_FIELDS, [])

    by = lambda pred: Counter(j["stage"] for j in js if pred(j))
    counts = {
        "source": CENSUS_URL,
        "counties": sum(j["kind"] == "county" for j in js),
        "places": sum(j["kind"] != "county" for j in js),
        "places_by_kind": dict(Counter(j["kind"] for j in js if j["kind"] != "county")),
        "population_2024": sum(j["population_2024"] for j in js if j["kind"] == "county"),
        "stages": STAGES,
        "by_stage": {s: by(lambda j: True).get(s, 0) for s in STAGES},
        "counties_by_stage": {s: by(lambda j: j["kind"] == "county").get(s, 0) for s in STAGES},
        "places_by_stage": {s: by(lambda j: j["kind"] != "county").get(s, 0) for s in STAGES},
        "population_in_lean": sum(j["population_2024"] for j in js
                                  if j["kind"] != "county" and STAGES.index(j["stage"]) >= STAGES.index("parsed")),
        "publishers": dict(Counter(j["publisher"] for j in js if j["publisher"])),
        "parsers": parser_needs(js),
    }
    (root / "results/local").mkdir(parents=True, exist_ok=True)
    (root / "results/local/counts.json").write_text(json.dumps(counts, indent=1) + "\n")
    print(f"local/jurisdictions.csv: {counts['counties']} counties, {counts['places']} places "
          f"({', '.join(f'{v} {k}' for k, v in counts['places_by_kind'].items())})")
    print("stages: " + ", ".join(f"{s} {counts['by_stage'][s]}" for s in STAGES))
    return js


def parser_needs(js):
    """For each vendor with at least one jurisdiction recorded: who uses it and how many people they hold."""
    out = {}
    for key, info in PARSERS.items():
        us = sorted((j for j in js if j["publisher"] == key), key=lambda j: -j["population_2024"])
        if not us:
            continue
        out[key] = {"name": PUBLISHERS[key]["name"], "work": f"tool-{key}-parser" if key != "own-site" else "",
                    "jurisdictions": [j["id"] for j in us],
                    "places": sum(j["kind"] != "county" for j in us),
                    "counties": sum(j["kind"] == "county" for j in us),
                    "place_population_2024": sum(j["population_2024"] for j in us if j["kind"] != "county"),
                    **info}
    return dict(sorted(out.items(), key=lambda kv: -kv[1]["place_population_2024"]))


# ---------------------------------------------------------------- the next step for one

def next_step(j):
    """What to do next for this jurisdiction, as plain text (used by show and by tools/site.py)."""
    pub = PUBLISHERS.get(j.get("publisher") or "", {})
    i = j["id"]
    s = j["stage"]
    if s == "listed":
        return ("FIND WHERE ITS CODE IS PUBLISHED (no claim needed, no setup)\n"
                + (f"Look for the regulations and orders of the {j['name']} Commissioners Court" if j["kind"] == "county"
                   else f"Look for the code of ordinances of the {j['kind'].title()} of {j['name']}")
                + ": start at the "
                f"{'county' if j['kind'] == 'county' else 'city'}'s own website, then the publishers' Texas lists "
                "(Municode https://library.municode.com/tx, American Legal https://codelibrary.amlegal.com/regions/tx, "
                "eCode360, Franklin Legal, municipalcodeonline.com).\n"
                "An agent may find the URL with a web search, but must not open pages on Municode, American Legal or "
                "eCode360: their robots.txt closes them to Claude.\n"
                f"Then add one line to local/sources.csv (id {i}; publisher one of: {', '.join(PUBLISHERS)}) "
                "in a pull request, or open a \"Local source\" issue with the URL and someone will add it.\n"
                "Small towns often have no codified ordinances online. That is an answer too: publisher \"none\", "
                "and say in notes what you checked.")
    if s == "located":
        closed = pub.get("claude") is False
        return ("SAVE A COPY OF THE CODE (claim it first: \"Claim: local-" + i + "\")\n"
                f"Publisher: {pub.get('name', j.get('publisher'))}. URL: {j.get('url')}\n"
                + ("This publisher's robots.txt closes it to Claude, so a person saves the copy in a browser; an "
                   "agent must not fetch these pages.\n" if closed else "")
                + f"How: {pub.get('save', '')}\n"
                "Write down the edition the code says it is current through (supplement number, last ordinance, date).\n"
                f"Then: python3 -I tools/local.py add . {i} <file>... --url <url> --edition \"<edition>\"\n"
                "It copies the files into data/raw/local/" + i + "/ (git ignores it) and writes local/manifests/"
                + i + ".json with each file's SHA-256. Commit the manifest and local/sources.csv, not the files.")
    if s == "saved":
        par = PARSERS.get(j.get("publisher") or "", {})
        vendor = ""
        if par and j.get("publisher") != "own-site":
            vendor = (f"This code is from {pub.get('name')}. Its parser is the work item tool-{j['publisher']}-parser "
                      f"(state: {par['status']}). If that parser exists, run it; if not, build it general for every "
                      f"{pub.get('name')} code, not for this city alone"
                      + (f", starting from {par['start']}" if par.get("start") else "") + ".\n")
        return ("PARSE IT INTO LEAN (claim it first: \"Claim: local-" + i + "\")\n"
                "Turn the saved copy into Lean data of the code's structure: chapters, articles, sections, their "
                f"labels and headings, under TxLaw/Local/{j['lean_name']}/.\n" + vendor +
                "Otherwise start from the parser closest to the "
                "publisher: for PDFs with a text layer, try tools/local_pdf.py first (Arlington, Dallas and Travis "
                "Counties); tools/houston_text.py and tools/houston.py read a Municode publication PDF (Houston); "
                "tools/harris.py reads saved municipalcodeonline pages (Harris County). Generalize rather than copy "
                "where you can. Record anomalies (misprints, sections out of order) in results/local/" + i + "/.\n"
                f"Set the lean column of local/sources.csv to TxLaw/Local/{j['lean_name']} and import the module "
                "from TxLaw.lean.")
    if s == "parsed":
        return ("CHECK ITS REFERENCES WITH THE KERNEL (claim it first: \"Claim: local-" + i + "\")\n"
                f"Write {j.get('lean') or 'TxLaw/Local/' + j['lean_name']}/Check.lean the way TxLaw/Houston/Check.lean "
                "does: every citation of one of its own sections, and every citation of a Texas code section, is proved "
                "to name something that exists, by decide +kernel; the ones that name nothing are listed and proved "
                "to name nothing.")
    if s == "checked":
        return ("WRITE RULES BLOCKS (claim each: \"Claim: local-" + i + "-<BlockName>\")\n"
                f"Write blocks in TxLaw/Rules/{j['lean_name']}/ in the shape of TxLaw/Rules/Houston/: fines, permit "
                "fees, deadlines, distances, hours. Set the rules column of local/sources.csv to that folder.")
    return ("JUDGE ITS RULES BLOCKS (no claim needed)\nRead each block against the ordinance and file a verdict, "
            "as CONTRIBUTING.md says. Then write more blocks for chapters no block covers yet.")


def show(root, ident):
    js = {j["id"]: j for j in read_csv(root / "local/jurisdictions.csv")}
    j = js.get(ident)
    if not j:
        cands = [k for k in js if ident.lower() in k]
        sys.exit(f"no jurisdiction {ident!r}" + (f"; did you mean: {', '.join(cands[:10])}" if cands else ""))
    for k in FIELDS:
        if j.get(k):
            print(f"{k:16} {j[k]}")
    print()
    print(next_step(j))


def nxt(root, stage, k=25):
    js = [j for j in read_csv(root / "local/jurisdictions.csv") if j["stage"] == stage]
    js.sort(key=lambda j: -int(j["population_2024"]))
    for j in js[:k]:
        print(f"{j['id']:40} {int(j['population_2024']):>10,}  {j['counties']}")
    print(f"... {len(js)} at stage {stage}")


# ---------------------------------------------------------------- recording a saved copy

def add(root, ident, files, url, edition, publisher, in_place):
    js = {j["id"]: j for j in read_csv(root / "local/jurisdictions.csv")}
    if ident not in js:
        sys.exit(f"no jurisdiction {ident!r}: see local/jurisdictions.csv or tools/local.py show")
    if publisher and publisher not in PUBLISHERS:
        sys.exit(f"unknown publisher {publisher!r}: one of {', '.join(PUBLISHERS)}")
    dst = root / "data/raw/local" / ident
    entries = []
    for f in files:
        p = Path(f).expanduser().resolve()
        if not p.is_file():
            sys.exit(f"not a file: {p}")
        h = hashlib.sha256(p.read_bytes()).hexdigest()
        if in_place:
            rel = str(p.relative_to(root)) if p.is_relative_to(root) else str(p)
        else:
            dst.mkdir(parents=True, exist_ok=True)
            shutil.copy2(p, dst / p.name)
            rel = f"data/raw/local/{ident}/{p.name}"
        entries.append({"file": rel, "bytes": p.stat().st_size, "sha256": h})
    mpath = root / "local/manifests" / f"{ident}.json"
    old = json.load(open(mpath)) if mpath.exists() else {}
    known = next((r for r in read_csv(root / "local/sources.csv") if r["id"] == ident), {})
    url = url or old.get("url") or known.get("url", "")
    edition = edition or old.get("edition") or known.get("edition", "")
    have = {e["file"]: e for e in old.get("files", [])}
    for e in entries:
        have[e["file"]] = e
    man = {"id": ident, "name": js[ident]["census_name"], "url": url, "edition": edition, "saved": date.today().isoformat(),
           "files": sorted(have.values(), key=lambda e: e["file"])}
    mpath.parent.mkdir(parents=True, exist_ok=True)
    mpath.write_text(json.dumps(man, indent=1) + "\n")
    # Keep local/sources.csv in step.
    spath = root / "local/sources.csv"
    rows = read_csv(spath)
    row = next((r for r in rows if r["id"] == ident), None)
    if row is None:
        row = {"id": ident}
        rows.append(row)
    for k, v in (("url", url), ("edition", edition), ("publisher", publisher)):
        if v:
            row[k] = v
    rows.sort(key=lambda r: r["id"])
    write_csv(spath, SOURCE_FIELDS, rows)
    print(f"{mpath.relative_to(root)}: {len(man['files'])} file(s)")
    build(root)


def main():
    a = sys.argv[1:]
    if not a or a[0] in ("-h", "--help"):
        print(__doc__)
        return
    cmd, rest = a[0], a[1:]
    root = Path(rest[0] if rest else ".").resolve()
    rest = rest[1:]
    if cmd == "fetch-census":
        fetch_census(root)
    elif cmd == "build":
        build(root)
    elif cmd == "show" and rest:
        show(root, rest[0])
    elif cmd == "next":
        nxt(root, rest[0] if rest else "listed")
    elif cmd == "add" and len(rest) >= 2:
        opts = {"--url": "", "--edition": "", "--publisher": ""}
        files, in_place, i = [], False, 1
        while i < len(rest):
            if rest[i] in opts:
                opts[rest[i]] = rest[i + 1]
                i += 2
            elif rest[i] == "--in-place":
                in_place = True
                i += 1
            else:
                files.append(rest[i])
                i += 1
        if not files:
            sys.exit("add: name at least one file")
        add(root, rest[0], files, opts["--url"], opts["--edition"], opts["--publisher"], in_place)
    else:
        print(__doc__)
        sys.exit(2)


if __name__ == "__main__":
    main()
