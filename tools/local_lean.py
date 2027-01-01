#!/usr/bin/env python3
"""Turn a parsed local code into Lean data and kernel-checked references.

Shared by the vendor readers (tools/local_pdf.py, ...). A reader hands over

    {"id": "arlington-city", "lean_name": "Arlington", "title": "...", "tool": "tools/local_pdf.py",
     "chapters": [{"id": "Animals", "title": "...", "file": "...",
                   "sections": [{"label": "1.01", "heading": "...", "paras": 3, "text": "..."}],
                   "listed": ["1.01", ...]}]}          # the chapter's own table of contents, if read

and `write` produces TxLaw/Local/<lean_name>/{Gen,Check}.lean, results/local/<id>/ and
data/derived/local/<id>/text.jsonl. Citations are found in plain words, as in tools/houston.py,
so they are candidates read off the print; what the kernel proves is that each one that resolves
names something, and that each one listed as dangling names no parsed heading.
"""
import collections
import csv
import json
import pathlib
import re
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import houston as H  # noqa: E402  the state-code citation patterns and corpus index

LABEL = r"(\d{1,4}[A-Z]?(?:[.-]\d{1,4}[A-Z]?){1,3}(?![\w])|\d{1,3}[A-Z]?(?![\w.-]))"
LOCAL = re.compile(r"(?:§§?|\b[Ss][Ee][Cc](?:[Tt][Ii][Oo][Nn])?[Ss]?\.?)\s*" + LABEL
                   + r"((?:(?:\([^)]{1,6}\))*(?:\s*,\s*(?:and\s+|or\s+)?|\s+(?:and|or|through|to)\s+)(?:\d{1,4}[A-Z]?(?:[.-]\d{1,4}[A-Z]?){1,3}(?![\w])))*)")
# What may follow a citation to show it is of some other document.
OTHER = re.compile(r"^\s*(?:\([^)]{1,8}\)\s*)*,?\s+(?:of|in)\s+(?:the\s+)?(?!this\b)(?:(?:\d{4}\s+)?[A-Z][\w.&'’-]*\s+){0,8}?"
                   r"(?:Code|Act|Statutes?|Constitution|Ordinance\s+(?:No\.?\s*)?\d|Charter|Manual|Regulations?|Law|Appendix)\b")
OF_CHAPTER = re.compile(r"^\s*(?:\([^)]{1,8}\)\s*)*,?\s+of\s+(?:the\s+)?[\"“]?([A-Z][\w,’' &-]{2,70}?)[\"”]?\s+[Cc][Hh][Aa][Pp][Tt][Ee][Rr]\b")
# "('62 Code, § 1-5-5)", "1995 Code, sec. 2.3": a history note naming a section of an earlier code.
PRIOR = re.compile(r"(?:['’‘]\d\d|\b(?:19|20)\d\d|\b[Pp]rior)\s+Code,?\s*$")
OF_THIS = re.compile(r"^\s*(?:\([^)]{1,8}\)\s*)*,?\s+of\s+this\b")


def lstr(s):
    s = "".join(c if c.isprintable() else " " for c in s)
    return '"' + s.replace("\\", "\\\\").replace('"', '\\"') + '"'


def norm_title(s):
    return re.sub(r"[^a-z]", "", s.lower().replace(" and ", " ").replace("&", " "))


# "TEX. LOC. GOV'T CODE, § 54.001", "Tex. Transp. Code § 545.352": the abbreviated names of the codes.
ABBREVIATED = [(re.compile(r"(?i)\b(?:Tex\.|Texas)\s+" + short + r"\s+Code(?:\s+Ann\.)?"), full + " Code") for short, full in (
    (r"Loc(?:\.|al)\s+Gov(?:['’]?t\.?|\.|ernment)", "Local Government"), (r"Gov(?:['’]?t\.?|\.)", "Government"),
    (r"Transp?\.", "Transportation"), (r"Occ\.", "Occupations"), (r"Fam\.", "Family"), (r"Prop\.", "Property"),
    (r"Alco\.\s+Bev\.", "Alcoholic Beverage"), (r"Health\s*&\s*Safety", "Health and Safety"), (r"Elec\.", "Election"),
    (r"Educ\.", "Education"), (r"Util\.", "Utilities"), (r"Nat\.\s+Res\.", "Natural Resources"), (r"Ins\.", "Insurance"),
    (r"Penal", "Penal"), (r"Tax", "Tax"), (r"Occupations", "Occupations"), (r"Water", "Water"))]


def citations(code, state):
    """Every citation in every section's text, sorted into what resolves and what does not."""
    chapters = code["chapters"]
    where = collections.defaultdict(list)      # label -> [(chap, sec)]
    for ci, ch in enumerate(chapters):
        for si, s in enumerate(ch["sections"]):
            where[s["label"].upper()].append((ci, si))
    per_chapter = sum(len(v) > 1 for v in where.values()) > max(3, len(where) // 20)
    by_title = {}
    for ci, ch in enumerate(chapters):
        by_title.setdefault(norm_title(ch["id"]), ci)
    out = collections.defaultdict(list)
    other = 0
    for ci, ch in enumerate(chapters):
        labels = [s["label"] for s in ch["sections"]]
        shapes = {re.sub(r"\d+", "9", re.sub(r"[A-Z]$", "", x)) for x in labels}
        majors = [int(re.match(r"\d+", x).group()) for x in labels if re.match(r"\d+", x)]
        for si, s in enumerate(ch["sections"]):
            text = s["text"]
            for pat, full in ABBREVIATED:
                text = pat.sub(full, text)
            spans = []
            for pat, name_g, num_g, tail_g in ((H.STATE_FIRST, 1, 3, 4), (H.STATE_AFTER, 5, 2, 3)):
                for m in pat.finditer(text):
                    if any(a < m.end() and m.start() < b for a, b in spans):
                        continue
                    spans.append((m.start(), m.end()))
                    abbr = H.STATE_CODES[m.group(name_g)]
                    chaps, secs = state[abbr]
                    for n in [m.group(num_g)] + re.findall(H.STATE_NUM, m.group(tail_g) or ""):
                        k = H.key_of(n)
                        if "." in n:
                            if n in secs:
                                out["st_ok"].append((ci, si, abbr, k, *secs[n]))
                            else:
                                out["st_bad"].append((ci, si, abbr, k, n))
                        elif n in chaps:
                            out["sc_ok"].append((ci, si, abbr, k, chaps[n]))
                        else:
                            out["st_bad"].append((ci, si, abbr, k, n))
            chars = list(text)
            for a, b in spans:
                chars[a:b] = " " * (b - a)
            rest = "".join(chars)
            for m in LOCAL.finditer(rest):
                tail = rest[m.end(): m.end() + 140]
                nums = [m.group(1)] + re.findall(r"\d{1,4}[A-Z]?(?:[.-]\d{1,4}[A-Z]?){1,3}", m.group(2) or "")
                if PRIOR.search(rest[max(0, m.start() - 24):m.start()]):
                    other += len(nums)
                    continue
                target = ci
                oc = OF_CHAPTER.match(tail)
                if oc and norm_title(oc.group(1)) not in ("", "this"):
                    t = by_title.get(norm_title(oc.group(1)))
                    if t is None:
                        other += len(nums)
                        continue
                    target = t
                elif not OF_THIS.match(tail) and OTHER.match(tail):
                    other += len(nums)
                    continue
                for n in nums:
                    n = n.upper()
                    major = int(re.match(r"\d+", n).group())
                    local_hit = [p for p in where.get(n, []) if p[0] == target]
                    if not local_hit and not per_chapter and not oc:
                        local_hit = where.get(n, [])[:1]
                    if local_hit:
                        out["ok"].append((ci, si, H.key_of(n), *local_hit[0]))
                        continue
                    # Not found: keep it only if it is shaped like this code's own numbers.
                    shape = re.sub(r"\d+", "9", re.sub(r"[A-Z]$", "", n))
                    if shape not in shapes or not majors or major > max(majors) + 3:
                        other += 1
                        continue
                    out["bad"].append((target, si if target == ci else 0, H.key_of(n), n, ci, si))
        for lab in ch.get("listed", []):
            k = H.key_of(lab)
            hit = [p for p in where.get(lab.upper(), []) if p[0] == ci]
            if hit:
                out["toc_ok"].append((ci, 0, k, *hit[0]))
            else:
                out["toc_bad"].append((ci, 0, k, lab))
    seen = {}
    for ci, ch in enumerate(chapters):
        for si, s in enumerate(ch["sections"]):
            key = (ci, s["label"].upper()) if per_chapter else s["label"].upper()
            if key in seen:
                out["dups"].append((H.key_of(s["label"]), *seen[key], ci, si))
            else:
                seen[key] = (ci, si)
    return out, other, per_chapter


def write_gen(path, code):
    n = code["lean_name"]
    secs = sum(len(c["sections"]) for c in code["chapters"])
    L = [f"-- Generated by {code['tool']}. Do not edit.", "import TxLaw.Local.Model", "",
         f"/-! {code['title']}: {len(code['chapters'])} chapters, {secs} sections. -/", "",
         "set_option maxRecDepth 100000", "", f"namespace TxLaw.Local.{n}", ""]
    for i, ch in enumerate(code["chapters"]):
        L.append(f"/-- {ch['title'][:100]} -/".replace("-/ ", "- ", 0))
        L.append(f"def c{i} : LChapter := ⟨0x{H.key_of(ch['id']):X}, {lstr(ch['id'])}, {lstr(ch['title'])}, [")
        L.append(",\n".join(f"  ⟨0x{H.key_of(s['label']):X}, {lstr(s['label'])}, {lstr(s['heading'])}, {s['paras']}⟩"
                             for s in ch["sections"]) + "]⟩")
        L.append("")
    L.append("def code : List LChapter := [" + ", ".join(f"c{i}" for i in range(len(code["chapters"]))) + "]")
    L += ["", f"end TxLaw.Local.{n}", ""]
    path.write_text("\n".join(L), encoding="utf-8")


def write_check(path, code, d, per_chapter):
    n = code["lean_name"]
    L = [f"-- Generated by {code['tool']}. Do not edit.", f"import TxLaw.Local.{n}.Gen", "import TxLaw.Corpus", "",
         f"/-! {code['title']}: what its citations say, checked by the kernel.",
         "Each list is data the generator found in the printed words; each theorem is proved by",
         "`decide +kernel`. " + ("Section numbers restart in each chapter, so a dangling citation is claimed"
                                  if per_chapter else "A dangling citation is claimed"),
         ("absent from the chapter it points into." if per_chapter else "absent from the whole code.") + " -/", "",
         "set_option maxRecDepth 100000", "", f"namespace TxLaw.Local.{n}.Check", "open TxLaw.Local", ""]
    names = {}

    def lst(name, typ, items, fmt, doc):
        # long list literals are slow to elaborate: split and join
        parts = []
        for k in range(0, len(items), 250):
            nm = f"{name}{k // 250}"
            parts.append(nm)
            L.append(f"private def {nm} : List {typ} := [")
            L.append(",\n".join("  " + fmt(x) for x in items[k:k + 250]) + "]")
            L.append("")
        L.extend([f"/-- {doc} -/", f"def {name} : List (List {typ}) := [{', '.join(parts)}]", ""])
        names[name] = len(items)

    ref = lambda r: f"⟨{r[0]}, {r[1]}, 0x{r[2]:X}, {r[3]}, {r[4]}⟩"
    miss = lambda r: f"⟨{r[0]}, {r[1]}, 0x{r[2]:X}⟩"
    lst("refs", "Ref", d["ok"], ref, f"Citations of a section of this code that resolve ({len(d['ok'])}).")
    lst("dangling", "Missing", d["bad"], miss, f"Citations of a section of this code that name no parsed heading ({len(d['bad'])}).")
    lst("contents", "Ref", d["toc_ok"], ref, f"Entries of a chapter's table of contents that name a parsed section ({len(d['toc_ok'])}).")
    lst("contentsMissing", "Missing", d["toc_bad"], miss,
        f"Entries of a chapter's table of contents with no matching heading in its body ({len(d['toc_bad'])}).")
    lst("stateRefs", "StateRef", d["st_ok"], lambda r: f"⟨{r[0]}, ⟨{r[1]}, .{r[2]}, 0x{r[3]:X}, {r[4]}, {r[5]}⟩⟩",
        f"Citations of a section of a Texas code that resolve against the state corpus ({len(d['st_ok'])}).")
    lst("stateChapRefs", "StateChapRef", d["sc_ok"], lambda r: f"⟨{r[0]}, ⟨{r[1]}, .{r[2]}, 0x{r[3]:X}, {r[4]}⟩⟩",
        f"Citations of a chapter of a Texas code that resolve ({len(d['sc_ok'])}).")
    lst("stateDangling", "StateDangling", d["st_bad"], lambda r: f"⟨{r[0]}, ⟨{r[0]}, {r[1]}, .{r[2]}, 0x{r[3]:X}⟩⟩",
        f"Citations of a Texas code naming no section and no chapter of it ({len(d['st_bad'])}).")
    lst("duplicates", "Twice", d["dups"], lambda p: f"⟨0x{p[0]:X}, {p[1]}, {p[2]}, {p[3]}, {p[4]}⟩",
        f"Section labels printed at two places ({len(d['dups'])}).")
    absent = "absentIn" if per_chapter else "absent"
    thms = [
        ("refs_resolve", "Every resolved citation names a section of this code, at the recorded place.",
         "refs.all (·.all (Ref.ok code)) = true"),
        ("dangling_name_nothing", "Every other section citation names no parsed heading.",
         f"dangling.all (·.all (Missing.{absent} code)) = true"),
        ("contents_resolve", "Every matched table-of-contents entry names a section of its chapter.",
         "contents.all (·.all (Ref.ok code)) = true"),
        ("contents_missing_real", "The unmatched table-of-contents entries really have no heading in their chapter.",
         "contentsMissing.all (·.all (Missing.absentIn code)) = true"),
        ("state_refs_resolve", "Every resolved citation of a Texas code section names a section of that code.",
         "stateRefs.all (·.all (fun r => r.ref.ok TxLaw.corpus)) = true"),
        ("state_chapter_refs_resolve", "Every resolved citation of a Texas code chapter names a chapter of that code.",
         "stateChapRefs.all (·.all (fun r => r.ref.ok TxLaw.corpus)) = true"),
        ("state_dangling_name_nothing", "Every other Texas code citation names no section and no chapter of the code it names.",
         "stateDangling.all (·.all (fun r => r.ref.absent TxLaw.corpus)) = true"),
        ("duplicates_real", "Every duplicate label really is at two different places.",
         "duplicates.all (·.all (Twice.ok code)) = true"),
    ]
    for name, doc, stmt in thms:
        L += [f"/-- {doc} -/", f"theorem {name} : {stmt} := by decide +kernel", ""]
    total = sum(len(c["sections"]) for c in code["chapters"])
    L += [f"#guard code.length == {len(code['chapters'])}",
          f"#guard (code.map (·.sections.length)).foldl (· + ·) 0 == {total}",
          "#guard code.all fun ch => ch.key == TxLaw.keyOf ch.id && ch.sections.all fun s => s.key == TxLaw.keyOf s.label"]
    for name, k in names.items():
        L.append(f"#guard ({name}.map List.length).foldl (· + ·) 0 == {k}")
    L += ["", f"end TxLaw.Local.{n}.Check", ""]
    text = "\n".join(L).replace("namespace TxLaw.Local." + n + ".Check\nopen TxLaw.Local\n",
                                f"namespace TxLaw.Local.{n}.Check\nopen TxLaw.Local TxLaw.Local.{n}\n")
    path.write_text(text, encoding="utf-8")


def write(root, code, anomalies=()):
    root = pathlib.Path(root)
    state = H.load_state(root)
    d, other, per_chapter = citations(code, state)
    out = root / "TxLaw" / "Local" / code["lean_name"]
    out.mkdir(parents=True, exist_ok=True)
    write_gen(out / "Gen.lean", code)
    write_check(out / "Check.lean", code, d, per_chapter)
    res = root / "results" / "local" / code["id"]
    res.mkdir(parents=True, exist_ok=True)
    ch = code["chapters"]

    def table(name, head, rows):
        with open(res / name, "w", newline="", encoding="utf-8") as f:
            w = csv.writer(f, lineterminator="\n")
            w.writerow(head)
            w.writerows(rows)

    table("chapters.csv", ["chapter", "title", "file", "sections"],
          [[c["id"], c["title"], c.get("file", ""), len(c["sections"])] for c in ch])
    table("dangling-local.csv", ["chapter", "section", "cites"],
          [[ch[r[4]]["id"], ch[r[4]]["sections"][r[5]]["label"], r[3]] for r in d["bad"]])
    table("dangling-state.csv", ["chapter", "section", "code", "cites"],
          [[ch[r[0]]["id"], ch[r[0]]["sections"][r[1]]["label"], r[2], r[4]] for r in d["st_bad"]])
    table("contents-missing.csv", ["chapter", "listed entry with no heading found"],
          [[ch[r[0]]["id"], r[3]] for r in d["toc_bad"]])
    table("anomalies.csv", ["kind", "where", "detail"], list(anomalies))
    der = root / "data" / "derived" / "local" / code["id"]
    der.mkdir(parents=True, exist_ok=True)
    with open(der / "text.jsonl", "w", encoding="utf-8") as f:
        for c in ch:
            for s in c["sections"]:
                f.write(json.dumps({"chapter": c["id"], "label": s["label"], "heading": s["heading"],
                                    "text": s["text"]}, ensure_ascii=False) + "\n")
    counts = {"chapters": len(ch), "sections": sum(len(c["sections"]) for c in ch),
              "numbering": "restarts in each chapter" if per_chapter else "through the whole code",
              "citations_resolved": len(d["ok"]), "citations_dangling": len(d["bad"]),
              "contents_entries_matched": len(d["toc_ok"]), "contents_entries_unmatched": len(d["toc_bad"]),
              "state_section_citations": len(d["st_ok"]), "state_chapter_citations": len(d["sc_ok"]),
              "state_dangling": len(d["st_bad"]), "citations_of_other_documents": other,
              "duplicate_labels": len(d["dups"])}
    (res / "counts.json").write_text(json.dumps(counts, indent=1) + "\n")
    return counts
