#!/usr/bin/env python3
"""Check every `Ruling` in the rules blocks against the opinion it cites. See docs/CASELAW.md.

    python3 -I tools/check_rulings.py <project root> [--no-dump]
    python3 -I tools/check_rulings.py <project root> --quote OPINION_ID "words"   (one quote only)
    python3 -I tools/check_rulings.py <project root> --quote-ag OPINION_ID "words"
    python3 -I tools/check_rulings.py <project root> --quote-statute CODE SECTION "words"

Runs `lake env lean tools/caselaw_dump.lean` (skip with --no-dump), which writes
data/derived/caselaw/questions.json and rulings.json, then checks each ruling:

  - the opinion's text is in git (data/opinions/<id>.txt, see tools/opinions.py);
  - `words` occurs in it word for word (spacing, quote marks and dashes normalized;
    "..." in `words` may stand for omitted text, each piece must occur in order);
  - `words` is at least 40 characters;
  - `court` matches the court data/opinions/index.json gives, CourtListener's unless noted (`highest` for tex, texcrimapp,
    and the Commission of Appeals; `appeals` for the courts of appeals);
  - the question it answers has no `Settled` stub left.

and each `AgOpinion` against data/opinions/ag/<id>.txt
(words present, at least 40 characters, the question exists; its stub stays),
writing results/caselaw-ag-opinions.csv.

Writes results/caselaw-rulings.csv and results/caselaw-rulings.json; exits 1 if
any ruling fails.
"""
import csv
import json
import pathlib
import re
import subprocess
import sys

HIGHEST = {"tex", "texcrimapp", "texcommnapp"}
APPEALS = re.compile(r"^(texapp|txctapp\d+[A-Z]?)$")


def norm(s):
    s = s.replace("’", "'").replace("‘", "'").replace("“", '"').replace("”", '"')
    s = s.replace("—", "-").replace("–", "-").replace(" ", " ").replace("­", "")
    s = re.sub(r"\s+", " ", s)
    return s.strip().lower()


def occurs(words, text):
    pieces = [norm(p) for p in re.split(r"\.\s?\.\s?\.|…", words) if norm(p)]
    t = norm(text)
    at = 0
    for p in pieces:
        i = t.find(p, at)
        if i < 0:
            return False
        at = i + len(p)
    return bool(pieces)


_SECTIONS = {}


def section_text(root, code, sect):
    """The text of one section, from data/derived/text."""
    if code not in _SECTIONS:
        path = root / f"data/derived/text/{code}.jsonl"
        rows = {}
        if path.exists():
            for line in open(path):
                r = json.loads(line)
                rows[r["label"]] = rows.get(r["label"], "") + "\n" + r["text"]
        _SECTIONS[code] = rows
    return _SECTIONS[code].get(sect)


def main(root, dump=True):
    if dump:
        r = subprocess.run(["lake", "env", "lean", "tools/caselaw_dump.lean"], cwd=root,
                           capture_output=True, text=True)
        print(r.stdout.strip())
        if r.returncode:
            print(r.stderr[-3000:], file=sys.stderr)
            raise SystemExit("caselaw_dump.lean failed")
    d = json.load(open(root / "data/derived/caselaw/rulings.json"))
    index = root / "data/opinions/index.json"
    court_of = {k: v["court"] for k, v in json.load(open(index)).items()} if index.exists() else {}
    stubbed = {s["question"] for s in d["stubs"]}
    odir = root / "data/opinions"
    rows, bad = [], 0
    for r in d["rulings"]:
        problems = []
        path = odir / f'{r["opinion"]}.txt'
        if not path.exists():
            problems.append("opinion not in data/opinions (run tools/opinions.py)")
        elif not occurs(r["words"], path.read_text()):
            problems.append("words not in the opinion")
        if len(r["words"]) < 40:
            problems.append("words shorter than 40 characters")
        court = court_of.get(str(r["opinion"]), "")
        if not court:
            problems.append("no court for the opinion in data/opinions/index.json")
        elif not ((court in HIGHEST) if r["court"] == "highest" else bool(APPEALS.match(court))):
            problems.append(f"court is {court}, not {r['court']}")
        if r["question"] in stubbed:
            problems.append("question still has a Settled stub")
        bad += bool(problems)
        rows.append({**r, "courtlistener_court": court, "problems": "; ".join(problems),
                     "ok": not problems})
    # Attorney General opinions: the words must be in the opinion; the stub stays.
    agdir = root / "data/opinions/ag"
    qnames = {q["name"] for q in json.load(open(root / "data/derived/caselaw/questions.json"))}
    ag_rows, ag_bad = [], 0
    for r in d.get("agOpinions", []):
        problems = []
        path = agdir / f'{r["opinion"]}.txt'
        if not path.exists():
            problems.append("opinion not in data/opinions/ag (run tools/opinions.py)")
        elif not occurs(r["words"], path.read_text()):
            problems.append("words not in the opinion")
        if len(r["words"]) < 40:
            problems.append("words shorter than 40 characters")
        if r["question"] not in qnames:
            problems.append("no such question")
        ag_bad += bool(problems)
        ag_rows.append({**r, "problems": "; ".join(problems), "ok": not problems})
    bad += ag_bad
    # A statute's words: they must be in the section, and the stub must be gone.
    st_rows, st_bad = [], 0
    for r in d.get("statuteAnswers", []):
        problems = []
        text = section_text(root, r["code"], r["sect"])
        if text is None:
            problems.append(f"no section {r['code']} {r['sect']} in data/derived/text")
        elif not occurs(r["words"], text):
            problems.append("words not in the section")
        if len(r["words"]) < 20:
            problems.append("words shorter than 20 characters")
        if r["question"] in stubbed:
            problems.append("question still has a Settled stub")
        st_bad += bool(problems)
        st_rows.append({**r, "problems": "; ".join(problems), "ok": not problems})
    bad += st_bad
    res = root / "results"
    with open(res / "caselaw-statute-answers.csv", "w", newline="") as f:
        cols = ["name", "question", "module", "citation", "code", "sect", "changed", "ok", "problems",
                "holding", "words"]
        w = csv.DictWriter(f, fieldnames=cols, extrasaction="ignore")
        w.writeheader()
        w.writerows(st_rows)
    for r in st_rows:
        if r["problems"]:
            print(f'FAIL {r["name"]}: {r["problems"]}')
    with open(res / "caselaw-ag-opinions.csv", "w", newline="") as f:
        cols = ["name", "question", "module", "citation", "opinion", "agrees", "ok", "problems",
                "holding", "words", "currency"]
        w = csv.DictWriter(f, fieldnames=cols, extrasaction="ignore")
        w.writeheader()
        w.writerows(ag_rows)
    for r in ag_rows:
        if r["problems"]:
            print(f'FAIL {r["name"]}: {r["problems"]}')
    with open(res / "caselaw-rulings.csv", "w", newline="") as f:
        cols = ["name", "question", "module", "citation", "opinion", "court", "courtlistener_court",
                "changed", "ok", "problems", "holding", "words", "currency"]
        w = csv.DictWriter(f, fieldnames=cols, extrasaction="ignore")
        w.writeheader()
        w.writerows(rows)
    summary = {"questions": len(json.load(open(root / "data/derived/caselaw/questions.json"))),
               "rulings": len(rows), "rulings_failing": bad, "stubs_left": len(d["stubs"]),
               "highest_court": sum(r["court"] == "highest" for r in rows),
               "definitions_changed": sum(bool(r["changed"]) for r in rows),
               "statute_answers": len(st_rows), "statute_answers_failing": st_bad,
               "ag_opinions": len(ag_rows), "ag_opinions_failing": ag_bad,
               "ag_disagree": sum(not r["agrees"] for r in ag_rows)}
    (res / "caselaw-rulings.json").write_text(json.dumps({"summary": summary, "rulings": rows}, indent=1) + "\n")
    for r in rows:
        if r["problems"]:
            print(f'FAIL {r["name"]}: {r["problems"]}')
    print(json.dumps(summary, indent=2))
    return 1 if bad else 0


if __name__ == "__main__":
    a = sys.argv[1:]
    if len(a) == 5 and a[1] == "--quote-statute":
        text = section_text(pathlib.Path(a[0]), a[2], a[3])
        ok = text is not None and occurs(a[4], text)
        print("found" if ok else ("no such section" if text is None else "NOT FOUND"))
        sys.exit(0 if ok else 1)
    if len(a) == 4 and a[1] in ("--quote", "--quote-ag"):
        root = pathlib.Path(a[0])
        raw = root / "data/raw/caselaw"
        found = sorted(str(p.relative_to(root)) for p in [*raw.glob("packets-wide/opinions"),
                                                           *raw.glob("run-*/opinions")])
        subs = ("data/opinions", "data/raw/caselaw/candidates/opinions", *found) if a[1] == "--quote" \
            else ("data/opinions/ag", "data/raw/ag-opinions/candidates/opinions")
        paths = [pathlib.Path(a[0]) / sub / f"{a[2]}.txt" for sub in subs]
        path = next((p for p in paths if p.exists()), paths[-1])
        ok = path.exists() and occurs(a[3], path.read_text())
        print("found" if ok else ("opinion not on disk" if not path.exists() else "NOT FOUND"))
        sys.exit(0 if ok else 1)
    dump = "--no-dump" not in a
    a = [x for x in a if x != "--no-dump"]
    if len(a) != 1:
        raise SystemExit(__doc__)
    sys.exit(main(pathlib.Path(a[0]).resolve(), dump))
