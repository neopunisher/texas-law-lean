#!/usr/bin/env python3
"""Every defined term in the Houston Code of Ordinances, and where two definitions of one term disagree.

usage: python3 -I tools/houston_defs.py [root]

Reads data/derived/houston/code.txt through tools/houston.py's parser and, for every section whose heading says
"Definition" (or whose text opens "The following words ... meanings"), splits the text into entries of the form
`<Term> means|shall mean|includes|has the meaning ... <definition>`. The print has lost its italics, so a term is
found as a capitalised phrase of up to eight words that starts a sentence and is followed by one of those verbs.

Writes results/houston/definitions.csv (one row per entry), results/houston/definition-clashes.csv (one row per
pair of entries for the same term), results/houston/definition-crossrefs.csv (one row per entry that points at
another section, and whether that section defines the term), results/houston/definitions-summary.json,
data/derived/houston/chapters/NN.md (each chapter's text, for reading), TxLaw/Houston/Defs.lean and
TxLaw/Houston/DefsCheck.lean (the entries and the kernel checks), and prints a summary. Clash kinds, the first
that fits:
  pointer        one of the two only says "has the meaning ... section N-N"
  identical      defined more than once with the same words
  extension      one of the two opens "includes" or "shall include": it adds to a definition, it is not one
  same-section   two different definitions of the term in one section
  vs-general     a chapter redefines a term that § 1-2 defines for the whole Code
  same-scope     two different definitions of the term in the same chapter and article: the reader cannot tell
                 which applies
  same-chapter   different definitions in different articles of one chapter
  cross-chapter  different definitions in different chapters (each is scoped to its own chapter or article, so this is
                 variation, not contradiction, unless one section reaches into the other)
"""
import csv
import difflib
import json
import pathlib
import re
import sys
from collections import defaultdict

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import houston as H  # noqa: E402

VERB = r"(?:means|shall mean|mean|includes|shall include|include|is defined as|has the meaning|has the same meaning|shall have the meaning|refers to)"
TERM = re.compile(
    r"(?:(?<=[.:;]\s)|(?<=\)\s)|^)"             # starts a sentence, or follows "(1) "
    r"(?:the term\s)?"
    r"[\"“]?((?:[A-Z0-9][\w()'’/&\-.]*|of|and|or|the|a|an|in|for|to|on|by|with)(?:\s(?:[\w()'’/&\-.]+)){0,7}?)[\"”]?"
    r",?\s" + VERB + r"\b")
SKIP_START = re.compile(r"^(?:The|This|Such|That|These|Each|Any|It|Unless|For|As|In|When|Whenever|If|Where|Nothing|No|All|Words|Terms?|the terms?)\b")


def norm_term(t):
    t = t.strip(" \"“”'’,.").lower()
    t = re.sub(r"\s+", " ", t)
    return t


def norm_def(d):
    d = d.lower()
    d = re.sub(r"\[[^\]]*\]", "", d)
    d = re.sub(r"[^a-z0-9 ]+", " ", d)
    return re.sub(r"\s+", " ", d).strip()


# "Public park. A publicly owned ..." : the term is a short capitalised phrase ending in a period, then the definition
TERM_DOT = re.compile(r"(?:(?<=[.:]\s)|(?<=\)\s)|^)([A-Z][\w'’/()\-]*(?:\s[\w'’/()\-]+){0,6})\.\s(?=[A-Z(\"“])")


# 'The term "department" when used in this chapter shall mean ...', anywhere in a sentence
TERM_THE = re.compile(r"\bthe term\s[\"“R]?\s?([\w\-]+(?:\s[\w\-]+){0,4}?)\s?[\"”R]?(?:,?\s(?:as|when) used in (?:this|the following) \w+)?,?\s(?:shall mean|means)\b", re.I)


# "Person. The word "person" shall extend ...", "Year, month. The word ...", "Computation of time. Except ..." (§ 1-2's style)
TERM_WORD = re.compile(r"(?:(?<=[.:]\s)|(?<=[.:][\"”]\s)|^)([A-Z][\w'’]*(?:,?\s[\w'’]+){0,5})\.\s?"
                       r"(?=The words?\b|The term\b|Whenever\b|Words\b|A word\b|Except\b|Where\b|\"Or\")")


def entries(text):
    """Split a definitions section's flattened text into (term, verb-and-definition) entries."""
    ms = [m for m in TERM.finditer(text) if not SKIP_START.match(m.group(1))]
    if len(ms) < 2:
        dots = [m for m in TERM_DOT.finditer(text) if not SKIP_START.match(m.group(1)) and not re.search(r"\d", m.group(1))]
        if len(dots) > len(ms):
            ms = dots
    if not ms:
        ms = list(TERM_THE.finditer(text))
    words = [m for m in TERM_WORD.finditer(text) if not SKIP_START.match(m.group(1))]
    if len(words) >= 3:  # a section mixing "X means ..." entries with "X. The word ..." entries
        taken = {m.start(1) for m in ms}
        ms = sorted(ms + [m for m in words if m.start(1) not in taken], key=lambda m: m.start(1))
    out = []
    for i, m in enumerate(ms):
        end = ms[i + 1].start() if i + 1 < len(ms) else len(text)
        body = text[m.end(1):end].strip(" \"”").lstrip(". ")
        body = re.sub(r"\s*\((?:Code \d{4}|Ord\. No\.).*$", "", body)  # history note at the end of the section
        out.append((m.group(1), body[:1200]))
    return out


def load(root):
    lines = H.read_lines(root / "data/derived/houston/code.txt")
    texts = [t for _, t in lines]
    find = lambda s, start=0: next(i for i in range(start, len(texts)) if texts[i] == s)
    toc_start = find("CHARTER")
    charter_start = next(i for i in range(toc_start, len(texts)) if texts[i].startswith("ARTICLE I. "))
    charter_end = find("CHARTER COMPARATIVE TABLE", charter_start)
    code_start = find("Chapter 1", charter_end)
    code_end = find("CODE COMPARATIVE TABLE", code_start)
    chapters = H.parse_code(lines[code_start:code_end], [])
    for ch in chapters:
        for s in ch["sections"]:
            s["text"] = H.flatten(s["body"])
    return chapters


def write_chapter_texts(root, chapters):
    """data/derived/houston/chapters/NN.md: each chapter's sections, heading, place and text, for reading."""
    d = root / "data/derived/houston/chapters"
    d.mkdir(parents=True, exist_ok=True)
    for c in chapters:
        out = [f"# Houston Code of Ordinances, Chapter {c['num']}: {c['title']}\n"]
        for s in c["sections"]:
            where = " / ".join(x for x in [(f"Art. {s['art']['id']} {s['art']['title']}" if s.get("art") else ""),
                                           (f"Div. {s['div']['id']} {s['div']['title']}" if s.get("div") else "")] if x)
            lab = s["label"] if s["last"] == s["label"] else f"{s['label']}—{s['last']}"
            out.append(f"\n## Sec. {lab}. {s['heading']}  [{where}] (PDF p. {s['page']})\n{s['text']}\n")
        (d / f"{c['num']:02d}.md").write_text("".join(out))


def main(root):
    root = pathlib.Path(root)
    chapters = load(root)
    write_chapter_texts(root, chapters)
    rows = []
    def_sections = 0
    for ci, ch in enumerate(chapters):
        for si, s in enumerate(ch["sections"]):
            head = s["heading"]
            text = s["text"]
            if not (re.search(r"definition", head, re.I) or re.search(r"following (?:words|terms)[^.]{0,80}mean", text[:300], re.I)):
                continue
            def_sections += 1
            for term, body in entries(text):
                rows.append({"ci": ci, "si": si, "chapter": ch["num"], "article": (s.get("art") or {}).get("id", ""), "division": (s.get("div") or {}).get("id", ""),
                             "section": s["label"], "heading": head, "term": term, "key": norm_term(term),
                             "definition": re.sub(r"\s+", " ", body)})

    by = defaultdict(list)
    for r in rows:
        by[r["key"]].append(r)

    text_of = {s["label"]: s["text"] for ch in chapters for s in ch["sections"]}
    REF = re.compile(r"^(?:has|shall have) the (?:same )?meaning\b[^.]*?\bsection ([\d]+-[\d.]*\d)")
    for r in rows:
        m = REF.match(r["definition"])
        r["refers_to"] = m.group(1) if m else ""
    # a "has the meaning in section X" entry is a pointer: does X use the term at all?
    crossrefs = []
    for r in rows:
        if not r["refers_to"]:
            continue
        tgt = r["refers_to"]
        key = re.sub(r" or .*", "", r["key"]).rstrip("s")
        defines = any(x["section"] == tgt and (x["key"].startswith(key) or key.startswith(x["key"])) for x in rows)
        mentions = key in text_of.get(tgt, "").lower()
        status = "defined there" if defines else ("mentioned, not defined" if mentions else
                                                  ("no such section" if tgt not in text_of else "not there"))
        if re.match(r"^\d+-\d+\.\d+$", tgt):
            status = "other code (FDA Food Code)"
        crossrefs.append({"section": r["section"], "term": r["term"], "refers_to": tgt,
                          "target_heading": next((s["heading"] for ch in chapters for s in ch["sections"] if s["label"] == tgt), ""),
                          "status": status})

    def is_ext(d):
        return bool(re.match(r"^(?:shall )?include", d))

    clashes = []
    for key, rs in sorted(by.items()):
        if len(rs) < 2:
            continue
        ds = [norm_def(r["definition"]) for r in rs]
        for i in range(len(rs)):
            for j in range(i + 1, len(rs)):
                a, b = rs[i], rs[j]
                sim = difflib.SequenceMatcher(None, ds[i], ds[j]).ratio()
                if a["refers_to"] or b["refers_to"]:
                    kind = "pointer"
                elif ds[i] == ds[j] or sim > 0.97:
                    kind = "identical"
                elif is_ext(a["definition"]) or is_ext(b["definition"]):
                    kind = "extension"
                elif a["section"] == b["section"]:
                    kind = "same-section"
                elif "1-2" in (a["section"], b["section"]):
                    kind = "vs-general"
                elif a["chapter"] == b["chapter"] and a["article"] == b["article"]:
                    kind = "same-scope"
                elif a["chapter"] == b["chapter"]:
                    kind = "same-chapter"
                else:
                    kind = "cross-chapter"
                clashes.append({"term": key, "kind": kind, "similarity": round(sim, 2),
                                "a_section": a["section"], "a_article": a["article"], "a_definition": a["definition"][:400],
                                "b_section": b["section"], "b_article": b["article"], "b_definition": b["definition"][:400]})

    out = root / "results/houston"
    with open(out / "definitions.csv", "w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=list(rows[0].keys()))
        w.writeheader()
        w.writerows(rows)
    with open(out / "definition-clashes.csv", "w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=list(clashes[0].keys()))
        w.writeheader()
        w.writerows(clashes)

    with open(out / "definition-crossrefs.csv", "w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=list(crossrefs[0].keys()))
        w.writeheader()
        w.writerows(crossrefs)
    cr = defaultdict(int)
    for c in crossrefs:
        cr[c["status"]] += 1

    kinds = defaultdict(int)
    for c in clashes:
        kinds[c["kind"]] += 1
    multi = {k: v for k, v in by.items() if len(v) > 1}
    summary = {
        "definition_sections": def_sections,
        "entries": len(rows),
        "distinct_terms": len(by),
        "terms_defined_more_than_once": len(multi),
        "terms_with_differing_definitions": len({c["term"] for c in clashes if c["kind"] not in ("identical", "extension", "pointer")}),
        "pointer_definitions": dict(sorted(cr.items())),
        "pairs_by_kind": dict(sorted(kinds.items())),
        "most_defined": sorted(((k, len(v)) for k, v in multi.items()), key=lambda x: -x[1])[:15],
    }
    lean = write_lean(root, chapters, rows)
    summary["lean"] = lean
    (out / "definitions-summary.json").write_text(json.dumps(summary, indent=1))
    print(json.dumps(summary, indent=1))


def letters(s):
    return "".join(c for c in s if c.isascii() and c.isalpha())


def alnum(s):
    return "".join(c for c in s if c.isascii() and c.isalnum())


def write_lean(root, chapters, rows):
    """TxLaw/Houston/Defs.lean (the entries, sorted by term key, and what the generator found) and
    TxLaw/Houston/DefsCheck.lean (the kernel checks)."""
    lstr = H.lstr
    place = {}
    for ci, ch in enumerate(chapters):
        for si, s in enumerate(ch["sections"]):
            place.setdefault(s["label"], (ci, si))
    for r in rows:
        r["_key"] = H.key_of(letters(r["term"]))
        r["_wording"] = H.key_of(alnum(r["definition"]))
    defs = sorted(rows, key=lambda r: (r["_key"], r["ci"], r["si"]))
    # runs of equal keys
    runs, i = [], 0
    while i < len(defs):
        j = i
        while j + 1 < len(defs) and defs[j + 1]["_key"] == defs[i]["_key"]:
            j += 1
        if j > i:
            runs.append((i, j - i + 1))
        i = j + 1
    differing = [r for r in runs if len({d["_wording"] for d in defs[r[0]:r[0] + r[1]]}) > 1]
    same = [r for r in runs if r not in differing]
    # pointers
    defined, missing = [], []
    for k, d in enumerate(defs):
        if not d["refers_to"] or d["refers_to"] not in place:
            continue
        ci, si = place[d["refers_to"]]
        ptr = (k, ci, si, H.key_of(d["refers_to"]))
        if any(e["ci"] == ci and e["si"] == si and e["_key"] == d["_key"] for e in defs):
            defined.append(ptr)
        else:
            text = chapters[ci]["sections"][si]["text"]
            missing.append((ptr, letters(d["term"].split(" or ")[0]).lower(), letters(text).lower()))
    absent = [m for m in missing if m[1] not in m[2]]
    mentioned = [m for m in missing if m[1] in m[2]]
    refers = [k for k, d in enumerate(defs) if d["refers_to"] and d["refers_to"] in place]
    unplaced = [d for d in defs if d["refers_to"] and d["refers_to"] not in place]

    def hdef(d):
        return (f'  ⟨{lstr(d["term"])}, {d["_key"]:#x}, {d["ci"]}, {d["si"]}, '
                f'{H.key_of(d["section"]):#x}, {"true" if d["refers_to"] and d["refers_to"] in place else "false"}, '
                f'{lstr(d["definition"])}, {d["_wording"]:#x}⟩')

    def ptr(p):
        return f"⟨{p[0]}, {p[1]}, {p[2]}, {p[3]:#x}⟩"

    def runs_l(rs):
        return "[" + ", ".join(f"({a}, {b})" for a, b in rs) + "]"

    CH = 400
    chunks = [defs[i:i + CH] for i in range(0, len(defs), CH)]
    g = ["-- Generated by tools/houston_defs.py from the Municode publication PDF. Do not edit.",
         "import TxLaw.Houston.DefsModel", "",
         f"/-! Houston Code of Ordinances: {len(defs)} entries of {sum(1 for _ in {d['_key'] for d in defs})} terms "
         "from the definitions sections, sorted by term key. -/", "",
         "set_option maxRecDepth 100000", "", "namespace TxLaw.Houston.Defs", ""]
    for n, c in enumerate(chunks):
        g.append(f"def d{n} : List HDef := [")
        g.append(",\n".join(hdef(d) for d in c) + "]")
        g.append("")
    g.append("/-- Every entry, sorted by term key. -/")
    g.append("def defs : List HDef := " + " ++ ".join(f"d{n}" for n in range(len(chunks))))
    g += ["", "/-- Terms defined more than once: (first entry, number of entries). -/",
          f"def repeated : List (Nat × Nat) := {runs_l(runs)}", "",
          "/-- Of those, the terms whose definitions use different words. -/",
          f"def differing : List (Nat × Nat) := {runs_l(differing)}", "",
          "/-- And those defined more than once in the same words. -/",
          f"def sameWords : List (Nat × Nat) := {runs_l(same)}", "",
          "/-- Pointers (\"has the meaning ascribed in section ...\") whose target section defines the term. -/",
          "def pointersDefined : List HPointer := [" + ", ".join(ptr(p) for p in defined) + "]", "",
          "/-- Pointers whose target does not: the term's letters and the target section's, lower-cased. -/",
          "def pointersMissing : List HMiss := [" + ",\n  ".join(
              f"⟨{ptr(p)}, {lstr(t)}, {lstr(x)}⟩" for p, t, x in missing) + "]", "",
          "end TxLaw.Houston.Defs", ""]
    (root / "TxLaw/Houston/Defs.lean").write_text("\n".join(g))

    first = lambda lab: next(k for k, d in enumerate(defs) if d["section"] == lab[0] and letters(d["term"]).lower() == lab[1])
    cbd26, cbd39 = first(("26-2", "centralbusinessdistrict")), first(("39-1", "centralbusinessdistrict"))
    a39, a26 = alnum(defs[cbd39]["definition"]), alnum(defs[cbd26]["definition"])
    i = 0
    while a39[i] == a26[i]:
        i += 1
    j = 0
    while a39[-1 - j] == a26[-1 - j]:
        j += 1
    m39, m26 = a39[i:len(a39) - j], a26[i:len(a26) - j]
    word39 = re.search(r"north\w*erly", defs[cbd39]["definition"]).group(0)
    word26 = re.search(r"north\w*erly", defs[cbd26]["definition"]).group(0)
    cP, cL, cQ = H.key_of(a39[:i]), j, H.key_of(a39[len(a39) - j:])
    c = ["-- Generated by tools/houston_defs.py. Do not edit.",
         "import TxLaw.Houston.Defs", "import TxLaw.Houston.Gen", "import TxLaw.Rules.Houston.Common", "",
         "/-! What the kernel checks about the Houston definitions (`TxLaw.Houston.Defs`).",
         "Every theorem is proved by `decide +kernel`; the `#guard`s recompute keys from the stored strings. -/", "",
         "set_option maxRecDepth 100000", "", "namespace TxLaw.Houston.DefsCheck",
         "open TxLaw.Houston TxLaw.Houston.Defs TxLaw.Houston.Gen", "",
         "/-- Every entry is in the section it says, at the place recorded. -/",
         "theorem defs_placed : defs.all (HDef.placed code) = true := by decide +kernel", "",
         "/-- The entries are sorted by term key, so each term's definitions stand together. -/",
         "theorem defs_sorted : keysSorted defs = true := by decide +kernel", "",
         "/-- The terms defined more than once are exactly the runs the generator listed. -/",
         "theorem repeated_exact : runsOf defs = repeated := by decide +kernel", "",
         "/-- And those defined in different words are exactly `differing`; the rest are `sameWords`. -/",
         "theorem differing_exact : repeated.filter (runDiffers defs) = differing := by decide +kernel", "",
         "theorem same_words_exact : repeated.filter (fun r => !runDiffers defs r) = sameWords := by decide +kernel", "",
         f"theorem counts : defs.length = {len(defs)} ∧ repeated.length = {len(runs)} ∧ differing.length = {len(differing)} := by decide +kernel", "",
         "/-- Every pointer names a section that exists, at the place recorded, and is the entry's own. -/",
         "theorem pointers_placed : pointersDefined.all (HPointer.placed code) = true ∧",
         "    pointersMissing.all (fun m => m.ptr.placed code) = true := by decide +kernel", "",
         "/-- Every entry that points somewhere is listed once, as resolved or missing. -/",
         f"theorem pointers_counted : (defs.filter (·.refers)).length = {len(refers)} ∧",
         f"    pointersDefined.length + pointersMissing.length = {len(refers)} := by decide +kernel", "",
         "/-- The resolved pointers resolve: the target section defines the term. -/",
         "theorem pointers_resolve : pointersDefined.all (HPointer.resolves defs) = true := by decide +kernel", "",
         "/-- The missing ones do not: no entry of the target section defines the term. -/",
         "theorem pointers_miss : pointersMissing.all (fun m => !m.ptr.resolves defs && m.ptr.src < defs.length) = true := by",
         "  decide +kernel", "",

         "/-- § 39-1 and § 26-2 define the central business district in different words, and the only",
         "difference is one word: their letters and digits agree before and after it, and where § 26-2 reads",
         f'"{word26}" § 39-1 reads "{word39}". Stated on the wording keys: `P`, then the',
         "differing letters, then the `L` letters of `Q`. -/",
         "theorem cbd_39_1_differs :",
         f"    (nth defs {cbd39}).map (·.wording) = some (({cP:#x} * 256 ^ {len(m39)} + {H.key_of(m39):#x}) * 256 ^ {cL} + {cQ:#x}) ∧",
         f"    (nth defs {cbd26}).map (·.wording) = some (({cP:#x} * 256 ^ {len(m26)} + {H.key_of(m26):#x}) * 256 ^ {cL} + {cQ:#x}) := by",
         "  decide +kernel", "",
         f"#guard keyOf {lstr(m39)} == {H.key_of(m39):#x} && keyOf {lstr(m26)} == {H.key_of(m26):#x}", "",
         "/-- Every term `TxLaw.Rules.Houston.Common.section1_2Terms` names has its own entry in § 1-2. -/",
         "theorem common_terms_in_1_2 :",
         "    TxLaw.Rules.Houston.Common.section1_2Terms.all (fun t => defs.any fun d =>",
         f"      d.key == keyOf (letters t) && d.secKey == {H.key_of('1-2'):#x}) = true := by",
         "  decide +kernel", "",
         "#guard defs.all fun d => keyOf (letters d.term) == d.key && keyOf (alnum d.text) == d.wording",
         f"-- In {len(absent)} of the missing pointers the term does not occur in the target section's text at all",
         "-- (computed: a substring search over whole sections is too slow for the kernel).",
         f"#guard (pointersMissing.filter HMiss.absent).length == {len(absent)}",
         "#guard pointersMissing.all fun m => match nth defs m.ptr.src with",
         "  | some d => (letters ((d.term.splitOn \" or \").headD \"\")).toLower == m.term | none => false", "",
         "end TxLaw.Houston.DefsCheck", ""]
    (root / "TxLaw/Houston/DefsCheck.lean").write_text("\n".join(c))
    return {"entries": len(defs), "terms": len({d["_key"] for d in defs}), "repeated": len(runs),
            "differing": len(differing), "same_words": len(same), "pointers": len(refers),
            "pointers_defined": len(defined), "pointers_missing": len(missing), "pointers_absent": len(absent),
            "pointers_mentioned": len(mentioned), "pointers_to_missing_sections": len(unplaced)}


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else ".")
