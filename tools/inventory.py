#!/usr/bin/env python3
"""Build the provision inventory: text, kind, and duplicate clusters for every section.

Writes  data/derived/text/<CODE>.jsonl   one line per section: label, heading, text, source note
        data/derived/sections.csv        one row per section: kind, signals, cluster ids
        results/inventory.json           counts by kind and by code, cluster statistics
        results/templates.csv            the largest clusters of sections with the same wording

    python3 -I tools/inventory.py <project root>

Kinds are assigned by rule, from the heading and wording. They sort the work;
they are not a legal classification.
"""
import collections
import csv
import hashlib
import html
import importlib.util
import json
import pathlib
import re
import sys

HERE = pathlib.Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location("generate", HERE / "generate.py")
generate = importlib.util.module_from_spec(spec)
spec.loader.exec_module(generate)

PARA = re.compile(r'<p style="text-indent:(\d+)ex;"[^>]*>(.*?)</p>', re.S)
NOTE = re.compile(r'<p class="left">(.*?)</p>', re.S)


def flat(fragment):
    return " ".join(html.unescape(re.sub(r"<[^>]+>", "", fragment)).split())


def body_and_note(span):
    body, notes = generate.paragraphs(span)
    lines = []
    for indent, inner in body:
        t = flat(inner)
        if t:
            lines.append(" " * max(0, (indent - 7) // 3) + t)
    return "\n".join(lines), " ".join(flat(n) for n in notes if flat(n))


GRADE = re.compile(r"Class [ABC] misdemeanor|state jail felony|felony of the (?:first|second|third) degree|capital felony", re.I)
SIGNALS = {
    "offense": re.compile(r"commits an offense|an offense under this", re.I),
    "grade": GRADE,
    "dollars": re.compile(r"\$\s?\d"),
    "days": re.compile(r"\b(?:\d+(?:st|nd|rd|th)|first|second|third|fifth|tenth|\w+ieth) day\b|\b\d+ (?:calendar |business |working )?days\b|\b\d+ (?:months|years)\b", re.I),
    "percent": re.compile(r"\bpercent\b|%", re.I),
    "age": re.compile(r"years of age|younger than \d+|\d+ years or older", re.I),
    "means": re.compile(r'"\s+(?:means|includes|has the meaning)', re.I),
    "may_not": re.compile(r"\bmay not\b|\bshall not\b", re.I),
    "civil_penalty": re.compile(r"civil penalty|administrative penalty", re.I),
}

# First match wins. (kind, heading pattern, text pattern)
KINDS = [
    ("definitions", r"\bDEFINITIONS?\b|\bMEANING OF\b", None),
    ("offense", r"\bOFFENSES?\b|CRIMINAL PENALT", r"commits an offense"),
    ("penalty", r"\bPENALT(Y|IES)\b|\bSANCTIONS?\b|\bFINES?\b", r"civil penalty|administrative penalty"),
    ("short_title_findings", r"SHORT TITLE|\bFINDINGS?\b|\bPURPOSES?\b|LEGISLATIVE INTENT|\bPOLICY\b", None),
    ("applicability", r"APPLICABILITY|\bEXEMPTIONS?\b|\bEXCEPTIONS?\b|\bEXCLUSIONS?\b|\bSCOPE\b|CONSTRUCTION OF|CONFLICT", None),
    ("fees_amounts", r"\bFEES?\b|\bCOSTS?\b|\bRATES?\b|\bAMOUNT\b|\bTAX\b|ASSESSMENT|COMPENSATION|SALAR", None),
    ("deadlines", r"DEADLINE|\bPERIOD\b|\bTIME\b|LIMITATIONS?\b|EXPIRATION|\bTERM OF\b|DURATION", None),
    ("eligibility", r"ELIGIB|QUALIFICATIONS?|REQUIREMENTS? FOR|LICENSE REQUIRED|REGISTRATION REQUIRED|PERMIT REQUIRED", None),
    ("governance", r"\bBOARD\b|COMMISSIONERS?\b|DIRECTORS?\b|\bMEMBERS(HIP)?\b|\bOFFICERS?\b|\bMEETINGS?\b|\bQUORUM\b|VACANC|PRESIDING|\bSTAFF\b|EMPLOYEES", None),
    ("funds", r"\bFUNDS?\b|\bACCOUNTS?\b|APPROPRIATION|\bBONDS?\b|\bGRANTS?\b|\bBUDGET\b", None),
    ("procedure", r"\bNOTICE\b|\bHEARINGS?\b|\bAPPEALS?\b|\bPETITION\b|APPLICATION|\bPROCEDURES?\b|\bFILING\b|\bREPORTS?\b|\bRECORDS?\b|JUDICIAL REVIEW|ENFORCEMENT|INVESTIGATION|COMPLAINT", None),
    ("powers_duties", r"\bPOWERS?\b|\bDUTIES\b|\bDUTY\b|\bAUTHORITY\b|\bRULES\b|RULEMAKING|ADMINISTRATION", None),
    ("prohibition", r"PROHIBIT|UNLAWFUL|\bRESTRICTIONS?\b", r"\bmay not\b"),
]
KINDS = [(k, re.compile(h, re.I) if h else None, re.compile(t, re.I) if t else None) for k, h, t in KINDS]


def kind_of(heading, text):
    for kind, hpat, _ in KINDS:
        if hpat and hpat.search(heading):
            return kind
    for kind, _, tpat in KINDS:
        if tpat and tpat.search(text):
            return kind
    return "other"


def h(s):
    return hashlib.sha1(s.encode("utf-8")).hexdigest()[:12]


def main(root):
    out = root / "data" / "derived"
    (out / "text").mkdir(parents=True, exist_ok=True)
    corpus = generate.load_corpus(root, [], [])
    rows = []
    exact, template = collections.Counter(), collections.Counter()
    sample = {}
    for code, _ in generate.CODES:
        final = out / "text" / f"{code}.jsonl"
        with open(str(final) + ".tmp", "w") as f:
            for ch in corpus[code]:
                # "CHAPTER 8026A. TWINWOOD MUNICIPAL UTILITY DISTRICT NO. 1" -> the name
                cname = re.sub(r"^(CHAPTER|ARTICLE|TITLE)\s+\S+\s*", "", ch.title, flags=re.I).strip().lower()
                for s in ch.sections:
                    text, note = body_and_note(s.html)
                    f.write(json.dumps({"label": s.label, "chapter": ch.id, "file": ch.file,
                                        "heading": s.heading, "text": text, "source": note}) + "\n")
                    # the wording, without the section's own number and heading
                    words = re.sub(r"^\s*(Sec|Art)\.\s*\S+\s*", "", text.replace("\n", " ")).lower()
                    e = h(words)
                    t = words
                    if cname and len(cname) > 8:
                        t = t.replace(cname, "<name>")
                    t = h(re.sub(r"\d+", "#", t))
                    exact[e] += 1
                    template[t] += 1
                    sample.setdefault(t, (code, s.label, s.heading))
                    sig = {k: bool(p.search(text)) for k, p in SIGNALS.items()}
                    rows.append({
                        "code": code, "chapter": ch.id, "label": s.label, "heading": s.heading,
                        "kind": kind_of(s.heading, text), "chars": len(text), "subdivisions": s.subs,
                        "grades": "|".join(sorted({g.lower() for g in GRADE.findall(text)})),
                        **{f"has_{k}": int(v) for k, v in sig.items()},
                        "computable": int(sig["dollars"]) + int(sig["days"]) + int(sig["percent"])
                        + int(sig["age"]) + int(sig["grade"]),
                        "exact": e, "template": t,
                    })
        import os
        os.replace(str(final) + ".tmp", final)  # readers never see a half-written file
    for r in rows:
        r["exact_copies"] = exact[r["exact"]]
        r["template_copies"] = template[r["template"]]
    with open(out / "sections.csv", "w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=list(rows[0]))
        w.writeheader()
        w.writerows(rows)

    by_kind = collections.Counter(r["kind"] for r in rows)
    by_code_kind = collections.defaultdict(collections.Counter)
    for r in rows:
        by_code_kind[r["code"]][r["kind"]] += 1
    inv = collections.OrderedDict()
    inv["sections"] = len(rows)
    inv["distinct_wordings"] = len(exact)
    inv["distinct_templates"] = len(template)
    inv["sections_in_a_repeated_template"] = sum(c for c in template.values() if c > 1)
    inv["repeated_templates"] = sum(1 for c in template.values() if c > 1)
    inv["by_kind"] = dict(by_kind.most_common())
    inv["signals"] = {k: sum(r[f"has_{k}"] for r in rows) for k in SIGNALS}
    inv["sections_with_a_number_to_compute"] = sum(1 for r in rows if r["computable"])
    inv["by_code"] = {c: dict(k.most_common()) for c, k in by_code_kind.items()}
    (root / "results" / "inventory.json").write_text(json.dumps(inv, indent=2) + "\n")
    with open(root / "results" / "templates.csv", "w", newline="") as f:
        w = csv.writer(f)
        w.writerow(["template", "copies", "example_code", "example_label", "example_heading"])
        for t, c in template.most_common(400):
            if c > 1:
                w.writerow([t, c, *sample[t]])
    print(json.dumps({k: v for k, v in inv.items() if k != "by_code"}, indent=2))


if __name__ == "__main__":
    main(pathlib.Path(sys.argv[1]).resolve())
