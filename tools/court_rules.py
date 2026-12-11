#!/usr/bin/env python3
"""Split the Texas court-rule PDFs into individual rules.

    python3 -I tools/court_rules.py <project root>

Reads   data/raw/court-rules/<SET>.pdf     (from txcourts.gov/rules-forms/rules-standards/)
Writes  data/derived/text/<SET>.jsonl       one line per rule: label, heading, text
        results/court-rules.json            rules per set, statute citations found in them

After this, `tools/show.py TRCP 4` prints Rule 4 of the Texas Rules of Civil Procedure.

Needs pdftotext (poppler). Two-column pages are split at their gutter and read
left column first. The splitter is a pattern: check a rule against the PDF
before relying on its text.
"""
import collections
import json
import pathlib
import re
import subprocess
import sys

SETS = {
    "TRCP": ("Texas Rules of Civil Procedure", r"(?:RULE|Rule)\s+(\d+[a-z]?)\.?"),
    "TRAP": ("Texas Rules of Appellate Procedure", r"Rule\s+(\d+)\.?"),
    "TRE": ("Texas Rules of Evidence", r"Rule\s+(\d+)\.?"),
    "TRJA": ("Texas Rules of Judicial Administration", r"Rule\s+(\d+[a-z]?)\.?"),
    "TDRPC": ("Texas Disciplinary Rules of Professional Conduct", r"(?:Rule\s+)?(\d\.\d\d)\.?"),
    "TRDP": ("Texas Rules of Disciplinary Procedure", r"(\d{1,2}\.\d{2})\.?"),
    # "Canon 1: Upholding the Integrity ..." -- the canons put a colon after the number
    "CJC": ("Texas Code of Judicial Conduct", r"(Canon\s+\d[A-Z]?)[.:]?"),
    # "Rule 1. General Provisions" heads a group; the rules are "1.1   Applicability of These
    # Rules. These rules govern ...", at the left margin, heading and text on one line
    "BYPASS": ("Rules for judicial bypass of parental notification", r"(?!\s)(\d\.\d{1,2})(?=\s{2})"),
    "JUDGE_DISCIPLINE": ("Disciplinary rules for judges and judicial candidates", r"Rule\s+(\d+[a-z]?)\.?"),
    "EFILE_CRIM": ("Statewide rules governing electronic filing in criminal cases", r"Rule\s+(\d+(?:\.\d+)?)\.?"),
}
# sets whose rule lines carry heading and text together; the heading ends at the first period
INLINE_HEADINGS = {"BYPASS"}
LEADER = re.compile(r"\.{4,}|\s\d{1,4}\s*$")


def split_columns(page):
    lines = page.split("\n")
    long_lines = [l for l in lines if len(l.rstrip()) > 60]
    if len(long_lines) < 8:
        return lines
    best, best_hits = None, 0
    for c in range(30, min(110, max(len(l) for l in long_lines))):
        hits = sum(1 for l in long_lines if len(l) > c + 2 and l[c - 1:c + 2].strip() == "")
        if hits > best_hits:
            best, best_hits = c, hits
    # a real gutter is blank in almost every long line, with text on both sides
    both = sum(1 for l in long_lines if best and l[:best].strip() and l[best:].strip())
    if not best or best_hits < 0.85 * len(long_lines) or both < 0.5 * len(long_lines):
        return lines
    left = [l[:best].rstrip() for l in lines]
    right = [l[best:].rstrip() for l in lines]
    return left + right


def text_lines(pdf):
    out = subprocess.run(["pdftotext", "-layout", str(pdf), "-"], capture_output=True, text=True, check=True).stdout
    lines = []
    for page in out.split("\f"):
        lines.extend(split_columns(page))
    return lines


def split_rules(lines, pattern, inline=False):
    head = re.compile(r"^\s*" + pattern + r"(?:\s+(.*\S))?\s*$")
    marks = []
    for i, l in enumerate(lines):
        m = head.match(l)
        if m and not LEADER.search(l) and len(l.strip()) < 140:
            marks.append((i, m.group(1), (m.group(2) or "").strip()))
    rules = collections.OrderedDict()
    for k, (i, label, heading) in enumerate(marks):
        end = marks[k + 1][0] if k + 1 < len(marks) else len(lines)
        first = ""
        # "1.8   Duties of Attorneys Ad Litem. An attorney ad litem must ..." -- the heading
        # ends at its first period; what follows on the line is the start of the text
        cut = inline and re.match(r"(.+?\.)\s+(\S.*)$", heading)
        if cut and len(cut.group(1)) < 90:
            heading, first = cut.group(1), cut.group(2)
        body = "\n".join(x.strip() for x in ([first] if first else []) + lines[i + 1:end] if x.strip())
        prev = rules.get(label)
        # a label seen twice (table of contents, running heads) keeps its longest body
        if prev is None or len(body) > len(prev["text"]):
            rules[label] = {"label": label, "heading": heading, "text": body}
    return list(rules.values())


STATUTE = re.compile(
    r"(?:Section|Sections|§§?|Chapter|Article)\s+(\d+[A-Z]?(?:\.\d+[A-Z]?)?)(?:\([^)]{1,8}\))*,?\s+(?:of the\s+)?(?:Texas\s+)?"
    r"(Civil Practice and Remedies Code|Code of Criminal Procedure|Family Code|Government Code|Penal Code|"
    r"Property Code|Estates Code|Health and Safety Code|Education Code|Election Code|Finance Code|"
    r"Business and Commerce Code|Business & Commerce Code|Insurance Code|Labor Code|Local Government Code|"
    r"Tax Code|Transportation Code|Human Resources Code|Occupations Code)"
)
NAMES = {
    "Civil Practice and Remedies Code": "CP", "Code of Criminal Procedure": "CR", "Family Code": "FA",
    "Government Code": "GV", "Penal Code": "PE", "Property Code": "PR", "Estates Code": "ES",
    "Health and Safety Code": "HS", "Education Code": "ED", "Election Code": "EL", "Finance Code": "FI",
    "Business and Commerce Code": "BC", "Business & Commerce Code": "BC", "Insurance Code": "IN",
    "Labor Code": "LA", "Local Government Code": "LG", "Tax Code": "TX", "Transportation Code": "TN",
    "Human Resources Code": "HR", "Occupations Code": "OC",
}


def main(root):
    raw = root / "data" / "raw" / "court-rules"
    out = root / "data" / "derived" / "text"
    out.mkdir(parents=True, exist_ok=True)
    statute = json.loads((root / "results" / "counts.json").read_text())  # only to confirm the corpus exists
    sec, chap = set(), set()
    for f in out.glob("*.jsonl"):
        if f.stem in SETS:
            continue
        for line in open(f):
            r = json.loads(line)
            sec.add((f.stem, r["label"].upper()))
            chap.add((f.stem, r["chapter"].upper()))
    report = collections.OrderedDict()
    faults = []
    for key, (name, pattern) in SETS.items():
        pdf = raw / f"{key}.pdf"
        if not pdf.exists():
            continue
        rules = split_rules(text_lines(pdf), pattern, key in INLINE_HEADINGS)
        with open(out / f"{key}.jsonl", "w") as f:
            for r in rules:
                f.write(json.dumps({"label": r["label"], "chapter": "", "file": pdf.name,
                                    "heading": r["heading"], "text": r["text"], "source": name}) + "\n")
        c = collections.Counter()
        for r in rules:
            flat = " ".join(r["text"].split())
            for num, code_name in STATUTE.findall(flat):
                code = NAMES[code_name]
                c["statute_citations"] += 1
                if (code, num.upper()) in sec or (code, num.upper()) in chap:
                    c["resolved"] += 1
                else:
                    c["not_found"] += 1
                    faults.append({"set": key, "rule": r["label"], "code": code, "target": num})
        report[key] = {"name": name, "rules": len(rules), **c}
    report["citation_faults"] = faults
    (root / "results" / "court-rules.json").write_text(json.dumps(report, indent=2) + "\n")
    print(json.dumps({k: v for k, v in report.items() if k != "citation_faults"}, indent=2))
    print(len(faults), "statute citations in the rules that name no section or chapter in the corpus")


if __name__ == "__main__":
    main(pathlib.Path(sys.argv[1]).resolve())
