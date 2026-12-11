#!/usr/bin/env python3
"""Linked data for the corpus and the Lean that formalizes it.

    python3 -I tools/rdf.py <project root>            write the graph
    python3 -I tools/rdf.py <project root> resolve "Penal Code § 31.03"
                                                      one section as JSON, with the
                                                      Lean declarations that formalize it

Reads   data/derived/text/<CODE>.jsonl     sections (tools/inventory.py)
        data/raw/html/<CODE>/*.htm         title / chapter / subchapter headings
        viewer/data/blocks/*.json          Lean declarations and the passages they cite
                                           (tools/viewer.py)
Writes  data/derived/rdf/<CODE>.ttl        every section of every code
        data/derived/rdf/lean.ttl          Lean files and declarations, txlo:formalizes
                                           links, and the paragraphs they point at
Vocabulary: ontology/txlaw.ttl.

owl:sameAs is used only for identity between identifiers of one section (this
graph's IRI and the Legislature's two URLs for it). A Lean declaration is tied
to text with txlo:formalizes, which is many-to-many; see the ontology for why
sameAs would be wrong there.

A section label printed twice in one code (results/duplicate-sections.csv) gets
the plain IRI for its first printing and "<label>~<file>~<n>" for the others.
None of them gets sameAs: the Legislature's URL names the label, so it cannot
tell the printings apart.
"""
import collections
import datetime
import html
import json
import pathlib
import re
import sys
import urllib.parse

HERE = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import generate  # noqa: E402

NS = "https://neopunisher.github.io/texas-law-lean/"
ID = NS + "id/"
REPO_BLOB = "https://github.com/neopunisher/texas-law-lean/blob/main/"
STATUTES = "https://statutes.capitol.texas.gov/"
CURRENT_THROUGH = "89th Legislature, 2nd Called Session, 2025"
RETRIEVED = "2026-12-10"

PREFIXES = """\
@base <https://neopunisher.github.io/texas-law-lean/id/> .
@prefix txlo:    <https://neopunisher.github.io/texas-law-lean/ns#> .
@prefix txl:     <https://neopunisher.github.io/texas-law-lean/id/> .
@prefix eli:     <http://data.europa.eu/eli/ontology#> .
@prefix owl:     <http://www.w3.org/2002/07/owl#> .
@prefix rdfs:    <http://www.w3.org/2000/01/rdf-schema#> .
@prefix xsd:     <http://www.w3.org/2001/XMLSchema#> .
@prefix dcterms: <http://purl.org/dc/terms/> .

"""

ACT = re.compile(r"Acts (\d{4}), \d+(?:st|nd|rd|th) Leg\.")
MONTHS = {m: i for i, m in enumerate(
    ["january", "february", "march", "april", "may", "june", "july", "august",
     "september", "october", "november", "december"], 1)}
EFFECTIVE_ON = re.compile(r"effective (?:on |until )?([A-Z][a-z]+) (\d{1,2}), (\d{4})")
DIVISION = re.compile(r"^(TITLE|SUBTITLE|CHAPTER|SUBCHAPTER|PART|ARTICLE)\s+(\S+?)\.?\s+(.*)$", re.I)
SCAN = re.compile(r'<p[^>]*\bcenter\b[^>]*>(.*?)</p>|<a name="([^"]*)"></a>', re.S | re.I)
LEVEL = {"TITLE": 0, "SUBTITLE": 1, "CHAPTER": 2, "ARTICLE": 2, "SUBCHAPTER": 3, "PART": 4}
CLASS = {"TITLE": "Title", "SUBTITLE": "Subtitle", "CHAPTER": "Chapter", "ARTICLE": "Chapter",
         "SUBCHAPTER": "Subchapter", "PART": "Part"}
SEC_WORD = {"CN": "§", "CR": "art.", "CV": "art.", "I1": "art."}


def seg(s):
    return urllib.parse.quote(str(s), safe="-._")


def lit(s):
    s = str(s).replace("\\", "\\\\").replace('"', '\\"').replace("\n", "\\n").replace("\r", "")
    return f'"{s}"'


def iri(u):
    """Relative to @base when under it."""
    return f"<{u[len(ID):]}>" if u.startswith(ID) else f"<{u}>"


def flat(s):
    return " ".join(html.unescape(re.sub(r"<[^>]+>", "", s)).split())


def code_names():
    return dict(generate.CODES)


def cite_of(code, label):
    if code == "CN":
        a, _, s = label.partition(".")
        return f"Tex. Const. art. {a}, § {s}"
    return f"{code_names()[code]} {SEC_WORD.get(code, '§')} {label}"


def status_of(heading, note, today):
    if re.search(r"\bREPEALED\b", heading, re.I):
        return "repealed"
    if re.search(r"\bEXPIRED\b", heading, re.I):
        return "expired"
    m = EFFECTIVE_ON.search(note or "")
    if m and m.group(1).lower() in MONTHS and "until" not in m.group(0):
        d = datetime.date(int(m.group(3)), MONTHS[m.group(1).lower()], int(m.group(2)))
        if d > today:
            return "not_yet_in_force"
    return "in_force"


def hierarchy(path, labels):
    """For one chapter file: [(divisions above, version note)] for each label in
    `labels` (the file's sections in printed order), matched in order."""
    t = path.read_text(encoding="utf-8", errors="replace")
    stack = {}
    pending = []
    out = []
    want = collections.deque(labels)
    for m in SCAN.finditer(t):
        if m.group(1) is not None:
            text = flat(m.group(1))
            d = DIVISION.match(text)
            if d:
                kind = d.group(1).upper()
                lvl = LEVEL[kind]
                stack = {k: v for k, v in stack.items() if k < lvl}
                stack[lvl] = (kind, d.group(2).rstrip("."), d.group(3).strip())
                pending = []
            elif text.lower().startswith("text of"):
                pending.append(text)
            continue
        name = m.group(2).strip()
        if want and name == want[0]:
            want.popleft()
            out.append(([stack[k] for k in sorted(stack)], " | ".join(pending)))
            pending = []
    while len(out) < len(labels):
        out.append(([], ""))
    return out


class Graph:
    def __init__(self, f):
        self.f = f

    def node(self, subject, *pairs):
        props = [(p, o) for p, o in pairs if o is not None and o != ""]
        body = " ;\n    ".join(f"{p} {o}" for p, o in props)
        self.f.write(f"{iri(subject)}\n    {body} .\n\n")


def write_code(root, code, out, today):
    recs = [json.loads(l) for l in open(root / "data" / "derived" / "text" / f"{code}.jsonl")]
    by_file = collections.defaultdict(list)
    for r in recs:
        by_file[r["file"]].append(r)
    count = collections.Counter(r["label"] for r in recs)
    seen = collections.Counter()
    code_iri = ID + seg(code)
    with open(out, "w") as f:
        f.write(PREFIXES)
        g = Graph(f)
        g.node(code_iri, ("a", "txlo:Code"), ("eli:title", lit(code_names()[code])),
               ("txlo:currentThrough", lit(CURRENT_THROUGH)),
               ("txlo:retrieved", lit(RETRIEVED) + "^^xsd:date"),
               ("dcterms:source", f"<https://tcss.legis.texas.gov/resources/Zips/{code}.htm.zip>"))
        divisions = {}
        for file, rs in by_file.items():
            stem = file[: -len(".htm")]
            places = hierarchy(root / "data" / "raw" / "html" / code / file, [r["label"] for r in rs])
            for r, (stack, note) in zip(rs, places):
                parent = code_iri
                for kind, num, name in stack:
                    d_iri = f"{parent}/{seg(kind.lower())}/{seg(num)}"
                    if kind in ("CHAPTER", "ARTICLE") and r["chapter"] != num:
                        # alternate files (bc.121.v3) share a number: keep them apart
                        d_iri = f"{code_iri}/file/{seg(stem)}"
                    if d_iri not in divisions:
                        divisions[d_iri] = True
                        g.node(d_iri, ("a", f"txlo:{CLASS[kind]}"), ("eli:number", lit(num)),
                               ("eli:title", lit(name)), ("eli:is_part_of", iri(parent)))
                    parent = d_iri
                label = r["label"]
                seen[label] += 1
                unique = count[label] == 1
                s_iri = f"{code_iri}/{seg(label)}"
                if seen[label] > 1:
                    s_iri += f"~{seg(stem)}~{seen[label]}"
                url = f"{STATUTES}Docs/{code}/htm/{code}.{stem.split('.', 1)[1].upper()}.htm#{label}"
                get = f"{STATUTES}GetStatute.aspx?Code={code}&Value={urllib.parse.quote(label)}"
                acts = ACT.findall(r["source"])
                cite = cite_of(code, label)
                status = status_of(r["heading"], note, today)
                same = [f"<{url}>", f"<{get}>"] if unique else []
                g.node(s_iri, ("a", "txlo:Section"), ("txlo:citation", lit(cite)),
                       ("eli:number", lit(label)), ("eli:title", lit(r["heading"])),
                       ("eli:is_part_of", iri(parent)),
                       ("txlo:status", lit(status)),
                       ("txlo:versionNote", lit(note) if note else None),
                       ("txlo:sourceCredit", lit(r["source"]) if r["source"] else None),
                       ("txlo:actsInSourceNote", f'"{len(acts)}"^^xsd:nonNegativeInteger'),
                       ("txlo:lastActYear", f'"{max(acts)}"^^xsd:gYear' if acts else None),
                       ("txlo:sourceUrl", f"<{url}>"),
                       ("txlo:sourceFile", lit(f"{code}/{file}")),
                       ("owl:sameAs", ", ".join(same) if same else None),
                       ("rdfs:seeAlso", None if unique else f"<{url}>"))
    return len(recs)


def passage_iri(key, path=()):
    pre, _, label = key.partition(":")
    u = f"{ID}{seg(pre)}/{seg(label)}"
    for p in path:
        u += "/" + seg(p)
    return u


def write_lean(root, out):
    """Returns {passage key: [lean decl summaries]} for resolve."""
    blocks = sorted((root / "viewer" / "data" / "blocks").glob("*.json"))
    by_key = collections.defaultdict(list)
    n_decl = n_link = 0
    with open(out, "w") as f:
        f.write(PREFIXES)
        g = Graph(f)
        paras_done = set()
        for b in blocks:
            d = json.loads(b.read_text())
            file_iri = ID + "lean/" + "/".join(seg(p) for p in d["file"].split("/"))
            g.node(file_iri, ("a", "txlo:LeanFile"), ("rdfs:label", lit(d["title"])),
                   ("rdfs:seeAlso", f"<{REPO_BLOB}{d['file']}>"))
            for p in d["passages"]:
                key = p["key"]
                sec = passage_iri(key)
                if ":" in key and key.split(":")[0] not in code_names():
                    # Harris County and Houston: no per-code file declares these
                    if sec not in paras_done:
                        paras_done.add(sec)
                        g.node(sec, ("a", "txlo:Section"), ("txlo:citation", lit(p["cite"])),
                               ("eli:title", lit(p.get("heading", ""))),
                               ("txlo:sourceCredit", lit(p.get("source", ""))))
                for para in p["paras"]:
                    path = para["path"]
                    if not path:
                        continue
                    u = passage_iri(key, path)
                    if u in paras_done:
                        continue
                    paras_done.add(u)
                    parent = passage_iri(key, path[:-1])
                    g.node(u, ("a", "txlo:Subdivision"), ("eli:is_part_of", iri(parent)),
                           ("txlo:path", lit("".join(f"({x})" for x in path))),
                           ("txlo:citation", lit(p["cite"] + "".join(f"({x})" for x in path))),
                           ("txlo:content", lit(para["text"])))
            for x in d["decls"]:
                if x["kind"] == "note":
                    continue
                name = x.get("full") or x["name"]
                if x["kind"] in ("example", "instance") or name == x["kind"] or x["kind"].startswith("norm:"):
                    u = f"{file_iri}/L{x['start']}"
                else:
                    u = ID + "lean/" + seg(name)
                n_decl += 1
                targets = [passage_iri(k, [s for s in path.split("/") if s]) for k, path in x["links"]]
                n_link += len(targets)
                g.node(u, ("a", "txlo:LeanTheorem" if x["kind"] == "theorem" else "txlo:LeanDeclaration"),
                       ("txlo:leanName", lit(name)), ("txlo:declarationKind", lit(x["kind"])),
                       ("txlo:inFile", iri(file_iri)),
                       ("txlo:startLine", f'"{x["start"]}"^^xsd:positiveInteger'),
                       ("txlo:endLine", f'"{x["end"]}"^^xsd:positiveInteger'),
                       ("rdfs:seeAlso", f"<{REPO_BLOB}{d['file']}#L{x['start']}-L{x['end']}>"),
                       ("txlo:formalizes", ", ".join(iri(t) for t in targets) if targets else None))
                for k, path in x["links"]:
                    by_key[k].append({"leanName": name, "kind": x["kind"], "file": d["file"],
                                      "lines": [x["start"], x["end"]],
                                      "formalizes": "".join(f"({s})" for s in path.split("/") if s),
                                      "id": u})
    return by_key, n_decl, n_link


def parse_cite(text):
    """'Penal Code § 31.03' / 'PE 31.03' / 'Tex. Const. art. 1, § 8' -> (code, label)."""
    text = text.strip()
    m = re.match(r"(?:Tex\.?\s*)?Const(?:itution)?\.?\s*art\.?\s*(\w+)\s*,?\s*§\s*(\S+)", text, re.I)
    if m:
        return "CN", f"{m.group(1)}.{m.group(2)}"
    m = re.match(r"([A-Z0-9]{2})[\s:]+(\S+)$", text)
    if m and m.group(1) in code_names():
        return m.group(1), m.group(2)
    names = sorted(code_names().items(), key=lambda kv: -len(kv[1]))
    for code, name in names:
        if text.lower().startswith(name.lower()):
            rest = re.sub(r"^(§+|art(icle)?\.?|sec(tion)?\.?)\s*", "", text[len(name):].strip(), flags=re.I)
            return code, rest.split("(")[0].strip()
    raise SystemExit(f"cannot read the citation: {text!r}")


def main(root, argv):
    rdf = root / "data" / "derived" / "rdf"
    rdf.mkdir(parents=True, exist_ok=True)
    today = datetime.date.fromisoformat(RETRIEVED)
    if argv and argv[0] == "resolve":
        code, label = parse_cite(" ".join(argv[1:]))
        recs = [json.loads(l) for l in open(root / "data" / "derived" / "text" / f"{code}.jsonl")]
        first = next((r for r in recs if r["label"] == label), None)
        if not first:
            raise SystemExit(f"{code} has no section {label}")
        # the hierarchy needs the file scan; run it for that one file
        rs = [r for r in recs if r["file"] == first["file"]]
        stack, note = hierarchy(root / "data" / "raw" / "html" / code / first["file"],
                                [r["label"] for r in rs])[rs.index(first)]
        stem = first["file"][: -len(".htm")]
        acts = ACT.findall(first["source"])
        blocks = sorted((root / "viewer" / "data" / "blocks").glob("*.json"))
        lean = []
        for b in blocks:
            d = json.loads(b.read_text())
            for x in d["decls"]:
                if x["kind"] == "note":
                    continue
                for k, path in x.get("links", []):
                    if k == f"{code}:{label}":
                        lean.append({"leanName": x.get("full") or x["name"], "kind": x["kind"],
                                     "formalizes": "".join(f"({s})" for s in path.split("/") if s),
                                     "source": f"{d['file']}#L{x['start']}-L{x['end']}"})
        url = f"{STATUTES}Docs/{code}/htm/{code}.{stem.split('.', 1)[1].upper()}.htm#{label}"
        print(json.dumps({
            "id": f"{ID}{seg(code)}/{seg(label)}",
            "sourceUrl": url,
            "citationShort": cite_of(code, label),
            "hierarchy": [f"{k} {n}—{t}" for k, n, t in stack],
            "heading": first["heading"],
            "actStatus": status_of(first["heading"], note, today),
            "versionNote": note or None,
            "currentThrough": CURRENT_THROUGH,
            "retrieved": RETRIEVED,
            "content": first["text"],
            "sourceCredit": first["source"],
            "actsInSourceNote": len(acts),
            "lastActYear": int(max(acts)) if acts else None,
            "duplicateLabel": sum(r["label"] == label for r in recs) > 1,
            "formalizedBy": lean,
        }, indent=2, ensure_ascii=False))
        return
    total = 0
    for code, _ in generate.CODES:
        total += write_code(root, code, rdf / f"{code}.ttl", today)
    by_key, n_decl, n_link = write_lean(root, rdf / "lean.ttl")
    print(f"{total} sections in {len(generate.CODES)} files; {n_decl} Lean declarations, "
          f"{n_link} txlo:formalizes links -> {rdf}")


if __name__ == "__main__":
    main(pathlib.Path(sys.argv[1]).resolve(), sys.argv[2:])
