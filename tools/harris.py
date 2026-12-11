#!/usr/bin/env python3
"""Harris County Code: structure and cross-references as Lean data.

    python3 -I tools/harris.py <project root>

Reads   data/raw/harris/hc_Chapter_NN.html   one chapter of the Harris County Code each, as
                                             rendered by harriscounty.municipalcodeonline.com
        TxLaw/Gen/<CODE>.lean                the state corpus, for chapter and section positions

Writes  TxLaw/Harris/Gen/CNN.lean            each chapter's provisions, in printed order
        TxLaw/Harris/Code.lean               the chapters joined
        TxLaw/Harris/Check.lean              references, with kernel-checked theorems
        data/derived/harris/text.jsonl       every provision's text, for rules blocks
        results/harris/*.csv, counts.json

A provision is any heading the site prints (chapter, subchapter, part, article,
section, appendix ...). Its identity is the site's own anchor name
(`Sec_1.01_Authority`), which is what the site's internal links point at.
"""
import collections
import csv
import html
import html.parser
import json
import pathlib
import re
import sys
import urllib.parse


def key_of(s: str) -> int:
    """TxLaw.keyOf: upper-case ASCII letters only (Lean's Char.toUpper), UTF-8 bytes, big-endian."""
    up = "".join(chr(ord(c) - 32) if "a" <= c <= "z" else c for c in s)
    return int.from_bytes(up.encode("utf-8"), "big")


def hexkey(s: str) -> str:
    k = key_of(s)
    return hex(k) if k else "0"


def lean_str(s: str) -> str:
    s = s.replace("\\", "\\\\").replace('"', '\\"').replace("\n", " ")
    return '"' + "".join(c if c.isprintable() else " " for c in s) + '"'


def clean(s: str) -> str:
    return re.sub(r"\s+", " ", html.unescape(s)).strip()


# ---------------------------------------------------------------- parsing

class Provision:
    def __init__(self, name, heading, depth):
        self.name, self.heading, self.depth = name, heading, depth
        self.text = []        # body text pieces
        self.paras = 0        # <p> and <li> with text
        self.links = []       # (href, link text)

    @property
    def label(self):
        h = self.heading
        for pat in (r"^Sec(?:tion)?\.?\s+([0-9][0-9A-Za-z.\-]*)\b",
                    r"^(?:Chapter|Subchapter|Part|Article|Division|Appendix|Attachment|Exhibit)\s+([0-9A-Z][0-9A-Za-z.\-]*)\b",
                    r"^([0-9]+(?:\.[0-9]+)*[A-Za-z]?)\s",
                    r"^([IVXL]+)\s"):
            m = re.match(pat, h)
            if m:
                return m.group(1).rstrip(".-")
        return ""


class ChapterParser(html.parser.HTMLParser):
    """Walks the rendered page. `div.phx-name` starts a provision; nesting of
    `div.toc` gives its depth. Table-of-contents links (`a.k-link`) are not text."""

    def __init__(self):
        super().__init__(convert_charrefs=True)
        self.provs = []
        self.divs = []           # stack: is this div a toc div
        self.in_head = False     # inside div.phx-name
        self.head_name = None
        self.head_text = []
        self.klink = 0           # depth inside a.k-link
        self.link = None         # (href, [text]) for a body link
        self.para = None         # collecting text of a p/li
        self.skip = 0            # inside script/style

    def cur(self):
        return self.provs[-1] if self.provs else None

    def handle_starttag(self, tag, attrs):
        a = dict(attrs)
        cls = (a.get("class") or "").split()
        if tag in ("script", "style"):
            self.skip += 1
        if tag == "div":
            self.divs.append("toc" in cls)
            if "phx-name" in cls:
                self.in_head, self.head_name, self.head_text = True, None, []
        elif tag == "a":
            href = a.get("href") or ""
            if self.in_head and "#name=" in href and self.head_name is None:
                self.head_name = href.split("#name=", 1)[1]
            elif "k-link" in cls:
                self.klink += 1
            elif self.cur() is not None and not self.in_head and href:
                self.link = (href, [])
        elif tag in ("p", "li") and self.cur() is not None and not self.in_head:
            self.para = []
        elif tag == "br" and self.cur() is not None and not self.in_head:
            self.cur().text.append("\n")

    def handle_endtag(self, tag):
        if tag in ("script", "style"):
            self.skip = max(0, self.skip - 1)
        if tag == "div":
            if self.in_head:
                self.in_head = False
                if self.head_name:
                    depth = sum(self.divs[:-1])
                    self.provs.append(Provision(urllib.parse.unquote(self.head_name),
                                                clean("".join(self.head_text)), depth))
            if self.divs:
                self.divs.pop()
        elif tag == "a":
            if self.klink:
                self.klink -= 1
            elif self.link is not None:
                href, txt = self.link
                self.cur().links.append((html.unescape(href), clean("".join(txt))))
                self.link = None
        elif tag in ("p", "li") and self.para is not None:
            if clean("".join(self.para)):
                self.cur().paras += 1
            self.cur().text.append("\n")
            self.para = None

    def handle_data(self, data):
        if self.skip:
            return
        if self.in_head:
            self.head_text.append(data)
            return
        if self.klink or self.cur() is None:
            return
        self.cur().text.append(data)
        if self.para is not None:
            self.para.append(data)
        if self.link is not None:
            self.link[1].append(data)


def parse_chapter(path):
    src = path.read_text()
    p = ChapterParser()
    p.feed(src)
    provs = p.provs
    if not provs or not provs[0].name.startswith("Chapter_"):
        raise SystemExit(f"{path}: first heading is not the chapter")
    base = provs[0].depth
    for pr in provs:
        pr.depth -= base
        pr.body = re.sub(r"[ \t\r\f\v]+", " ", "".join(pr.text))
        pr.body = re.sub(r"\s*\n\s*", "\n", pr.body).strip()
    return provs


# ---------------------------------------------------------------- the state corpus, as the Lean data has it

GEN_CHAP = re.compile(r'^def c(\d+) : Chapter := ⟨0x[0-9A-F]+, "([^"]*)"', re.M)
GEN_SEC = re.compile(r'^\s*⟨0x[0-9A-F]+, "([^"]*)",', re.M)


def load_state(root):
    """code -> (list of chapter ids, {chapter id: index}, {label: (chap idx, sec idx)} first occurrence)."""
    state = {}
    for f in sorted((root / "TxLaw" / "Gen").glob("*.lean")):
        code = f.stem
        src = f.read_text()
        starts = [(m.start(), int(m.group(1)), m.group(2)) for m in GEN_CHAP.finditer(src)]
        chaps, cidx, sidx = [], {}, {}
        for i, (pos, n, cid) in enumerate(starts):
            end = starts[i + 1][0] if i + 1 < len(starts) else len(src)
            assert n == i, (code, n, i)
            chaps.append(cid)
            cidx.setdefault(cid.upper(), i)
            body = src[pos:end].split("\n", 1)[1]
            for j, m in enumerate(GEN_SEC.finditer(body)):
                sidx.setdefault(m.group(1).upper(), (i, j))
        state[code] = (chaps, cidx, sidx)
    return state


STATUTE = re.compile(r"statutes\.capitol\.texas\.gov/docs/([A-Z0-9]{2})/htm/\1\.([0-9A-Z]+)\.htm(.*)$", re.I)
STATUTE_Q = re.compile(r"statutes\.capitol\.texas\.gov/\?.*\bcode=([A-Z0-9]{2})&chapter=\1\.([0-9A-Z]+)", re.I)

# A section named by the link: its fragment (`#551.043`, or a text fragment that
# starts at the section's own heading, `:~:text=Sec. 551.043.`), else the link's words.
FRAG_SEC = re.compile(r"^#(?::~:text=(?:Sec|Art)\.\s+)?([0-9]+[A-Z]?\.[0-9A-Z]+)", re.I)
TEXT_SEC = re.compile(r"(?:Sec(?:tion)?s?\.?|Art(?:icle)?\.?|§)\s*([0-9]+[A-Z]?\.[0-9A-Z]+)", re.I)


def statute_target(href, text):
    """(code, chapter id, section label or None) for a link into the state's statutes, else None."""
    m = STATUTE.search(href)
    if m:
        code, chap, rest = m.group(1).upper(), m.group(2).upper(), urllib.parse.unquote(m.group(3))
    else:
        m = STATUTE_Q.search(href)
        if not m:
            return None
        code, chap, rest = m.group(1).upper(), m.group(2).upper(), ""
    cands = [mm.group(1) for mm in FRAG_SEC.finditer(rest)] + [mm.group(1) for mm in TEXT_SEC.finditer(text or "")]
    for lab in cands:
        lab = lab.upper().rstrip(".")
        if lab.split(".")[0] == chap:
            return code, chap, lab
    return code, chap, None


INTERNAL = re.compile(r"^(?:https?://harriscounty\.municipalcodeonline\.com)?/?book\?type=ordinances#name=([^#]+)", re.I)


def internal_target(href):
    m = INTERNAL.match(href)
    if not m:
        return None
    name = urllib.parse.unquote(m.group(1)).split(":~:")[0]
    return name


# ---------------------------------------------------------------- main

def main(root):
    raw = root / "data" / "raw" / "harris"
    files = sorted(raw.glob("hc_Chapter_*.html"), key=lambda p: int(re.search(r"(\d+)", p.stem).group(1)))
    chapters = []   # (num, title, provs)
    for f in files:
        provs = parse_chapter(f)
        num = int(re.search(r"(\d+)", f.stem).group(1))
        chapters.append((num, provs[0].heading, provs))

    state = load_state(root)

    # where each anchor name is: first occurrence wins, every one recorded
    where = collections.defaultdict(list)
    for ci, (_, _, provs) in enumerate(chapters):
        for pi, pr in enumerate(provs):
            where[key_of(pr.name)].append((ci, pi))

    out_res = root / "results" / "harris"
    out_res.mkdir(parents=True, exist_ok=True)
    rows = collections.defaultdict(list)
    sec_refs = collections.defaultdict(list)    # ci -> (src, code, label, chap idx, sec idx)
    chap_refs = collections.defaultdict(list)   # ci -> (src, code, chap id, chap idx)
    st_dangling = []                            # (ci, src, code, label)
    in_refs = collections.defaultdict(list)     # ci -> (src, name, tci, tpi)
    in_dangling = []                            # (ci, src, name)
    hosts = collections.Counter()
    for ci, (num, _, provs) in enumerate(chapters):
        for pi, pr in enumerate(provs):
            for href, text in pr.links:
                st = statute_target(href, text)
                if st:
                    code, chap, sec = st
                    if code not in state:
                        rows["link-defects"].append([num, pr.name, href, text, f"unknown code {code}"])
                        continue
                    chaps, cidx, sidx = state[code]
                    if sec and sec in sidx:
                        c, s = sidx[sec]
                        sec_refs[ci].append((pi, code, sec, c, s))
                    elif sec:
                        st_dangling.append((ci, pi, code, sec))
                        rows["dangling-state-refs"].append([num, pr.name, code, sec, href, text])
                    elif chap in cidx:
                        chap_refs[ci].append((pi, code, chap, cidx[chap]))
                    else:
                        st_dangling.append((ci, pi, code, chap))
                        rows["dangling-state-refs"].append([num, pr.name, code, chap, href, text])
                    continue
                name = internal_target(href)
                if name is not None:
                    if key_of(name) in where:
                        tci, tpi = where[key_of(name)][0]
                        in_refs[ci].append((pi, name, tci, tpi))
                    else:
                        in_dangling.append((ci, pi, name))
                        rows["dangling-internal-refs"].append([num, pr.name, name, text])
                    continue
                if href.startswith("/") or href.startswith("{") or "Cross%20Reference" in href:
                    rows["link-defects"].append([num, pr.name, href, text, "not a link the site can follow"])
                    continue
                host = re.sub(r"^[a-z]+://([^/]+).*$", r"\1", href, flags=re.I)
                hosts[host] += 1

    # A dangling internal link usually means the editor typed an anchor the site
    # does not have (`Section_8_...` for `Sec_8_...`). Say what its number names
    # in the citing chapter, or in the chapter its words name. Computed, not proved.
    for ci, pi, name in in_dangling:
        num = chapters[ci][0]
        lab = re.match(r"^(?:Sec(?:tion)?|Article|Exhibit|Attachment|Subchapter)?_?\.?_?([0-9A-Z]+(?:\.[0-9]+)?[a-z]?)_", name, re.I)
        found = ""
        if lab:
            want = lab.group(1).upper().strip('"')
            for tci, (tnum, _, tprovs) in enumerate(chapters):
                if tci != ci and not name.startswith("Subchapter_"):
                    continue
                for tpi, tp in enumerate(tprovs):
                    if tp.label.upper() == want or (name.startswith("Subchapter_") and tp.name.startswith("Subchapter_" + want + "_")):
                        found = f"{tnum}:{tp.name}"
                        break
                if found:
                    break
        rows["dangling-internal-by-label"].append([num, chapters[ci][2][pi].name, name, found])

    dups = [(n, locs) for n, locs in where.items() if len(locs) > 1]
    for n, locs in dups:
        rows["duplicate-anchors"].append([chapters[locs[0][0]][2][locs[0][1]].name, " ".join(f"{chapters[c][0]}:{p}" for c, p in locs)])

    # ---- text for rules blocks
    der = root / "data" / "derived" / "harris"
    der.mkdir(parents=True, exist_ok=True)
    with open(der / "text.jsonl", "w") as fh:
        for num, _, provs in chapters:
            for pi, pr in enumerate(provs):
                fh.write(json.dumps({"chapter": num, "index": pi, "name": pr.name, "label": pr.label,
                                     "heading": pr.heading, "depth": pr.depth, "paragraphs": pr.paras,
                                     "text": pr.body}, ensure_ascii=False) + "\n")

    # ---- Lean: per-chapter data
    gen = root / "TxLaw" / "Harris" / "Gen"
    gen.mkdir(parents=True, exist_ok=True)
    for old in gen.glob("C*.lean"):
        old.unlink()
    for num, title, provs in chapters:
        lines = [
            "-- Generated by tools/harris.py from the Harris County Code as published online. Do not edit.",
            "import TxLaw.Harris.Model", "",
            f"/-! Harris County Code, {title}: {len(provs)} provisions. -/", "",
            "set_option maxRecDepth 100000", "",
            f"namespace TxLaw.Harris.Gen.C{num:02d}", "",
            f"def chapter : HChapter := ⟨{num}, {lean_str(title)}, ["]
        body = []
        for pr in provs:
            body.append(f"  ⟨{hexkey(pr.name)}, {lean_str(pr.name)}, {hexkey(pr.label)}, {lean_str(pr.label)}, "
                        f"{lean_str(pr.heading)}, {pr.depth}, {pr.paras}⟩")
        lines.append(",\n".join(body) + "]⟩")
        lines += ["", f"end TxLaw.Harris.Gen.C{num:02d}", ""]
        (gen / f"C{num:02d}.lean").write_text("\n".join(lines))

    code_lines = ["-- Generated by tools/harris.py. Do not edit."]
    code_lines += [f"import TxLaw.Harris.Gen.C{num:02d}" for num, _, _ in chapters]
    code_lines += ["", "namespace TxLaw.Harris", "",
                   "/-- The chapters of the Harris County Code that hold text, in chapter order.",
                   "Chapters the site marks [Reserved For Future Expansion] are left out. -/",
                   "def code : List HChapter := ["]
    code_lines.append(",\n".join(f"  Gen.C{num:02d}.chapter" for num, _, _ in chapters) + "]")
    code_lines += ["", "end TxLaw.Harris", ""]
    (root / "TxLaw" / "Harris" / "Code.lean").write_text("\n".join(code_lines))

    # ---- Lean: checks
    n_sec = sum(len(v) for v in sec_refs.values())
    n_chap = sum(len(v) for v in chap_refs.values())
    n_in = sum(len(v) for v in in_refs.values())
    n_prov = sum(len(p) for _, _, p in chapters)
    L = ["-- Generated by tools/harris.py. Do not edit.",
         "import TxLaw.Corpus", "import TxLaw.Harris.Code", "",
         "/-!",
         "# Harris County Code: references checked by the kernel",
         "",
         f"{n_sec} links to a section of a Texas code, {n_chap} to a chapter, {len(st_dangling)} that name",
         f"nothing in the code they point at; {n_in} links from one county provision to another,",
         f"{len(in_dangling)} that name no provision of the county code.",
         "-/", "",
         "set_option maxRecDepth 100000", "",
         "namespace TxLaw.Harris.Check", ""]

    def chunk(xs, n=300):
        for i in range(0, len(xs), n):
            yield xs[i:i + n]

    sec_names, chap_names, in_names = [], [], []
    for ci in sorted(sec_refs):
        for k, part in enumerate(chunk(sec_refs[ci])):
            nm = f"s{ci}_{k}"; sec_names.append(nm)
            L.append(f"/-- Chapter {chapters[ci][0]}: links to a section of a Texas code. -/")
            L.append(f"def {nm} : List SecRef := [")
            L.append(",\n".join(f"  ⟨{s}, .{code}, {hexkey(lab)}, {c}, {x}⟩ /- {lab} -/" for s, code, lab, c, x in part) + "]")
            L.append("")
    for ci in sorted(chap_refs):
        for k, part in enumerate(chunk(chap_refs[ci])):
            nm = f"h{ci}_{k}"; chap_names.append(nm)
            L.append(f"/-- Chapter {chapters[ci][0]}: links to a chapter of a Texas code. -/")
            L.append(f"def {nm} : List ChapRef := [")
            L.append(",\n".join(f"  ⟨{s}, .{code}, {hexkey(cid)}, {c}⟩ /- ch. {cid} -/" for s, code, cid, c in part) + "]")
            L.append("")
    for ci in sorted(in_refs):
        for k, part in enumerate(chunk(in_refs[ci])):
            nm = f"i{ci}_{k}"; in_names.append(nm)
            L.append(f"/-- Chapter {chapters[ci][0]}: links to another provision of the county code. -/")
            L.append(f"def {nm} : List InRef := [")
            L.append(",\n".join(f"  ⟨{ci}, {s}, {hexkey(name)}, {tc}, {tp}⟩" for s, name, tc, tp in part) + "]")
            L.append("")

    def joined(names):
        return "[" + ", ".join(names) + "]"

    L += ["/-- Every link to a section of a Texas code, by citing chapter. -/",
          f"def sectionRefs : List (List SecRef) := {joined(sec_names)}", "",
          "/-- Every link to a chapter of a Texas code, by citing chapter. -/",
          f"def chapterRefs : List (List ChapRef) := {joined(chap_names)}", "",
          "/-- Every link from one county provision to another. -/",
          f"def internalRefs : List (List InRef) := {joined(in_names)}", "",
          "/-- Links into a Texas code whose target is no section and no chapter of that code. -/",
          "def stateDangling : List Dangling := ["]
    L.append(",\n".join(f"  ⟨{ci}, {s}, .{code}, {hexkey(lab)}⟩ /- {code} {lab} -/" for ci, s, code, lab in st_dangling) + "]")
    L += ["", "/-- Links to a county provision that the county code does not have. -/",
          "def internalDangling : List InDangling := ["]
    L.append(",\n".join(f"  ⟨{ci}, {s}, {hexkey(name)}⟩ /- {name} -/" for ci, s, name in in_dangling) + "]")
    L += ["",
          f"/-- Each of the {n_sec} links to a section of a Texas code names a section that exists,",
          "at the place in the state corpus that the link records. -/",
          "theorem section_links_resolve : sectionRefs.all (·.all (SecRef.ok corpus)) = true := by",
          "  decide +kernel", "",
          f"/-- Each of the {n_chap} links to a chapter of a Texas code names a chapter that exists. -/",
          "theorem chapter_links_resolve : chapterRefs.all (·.all (ChapRef.ok corpus)) = true := by",
          "  decide +kernel", "",
          f"/-- Each of the {len(st_dangling)} dangling links names no section and no chapter of its code. -/",
          "theorem state_dangling_absent : stateDangling.all (Dangling.absent corpus) = true := by",
          "  decide +kernel", "",
          f"/-- Each of the {n_in} internal links names a provision that is where the link records. -/",
          "theorem internal_links_resolve : internalRefs.all (·.all (InRef.ok code)) = true := by",
          "  decide +kernel", "",
          f"/-- Each of the {len(in_dangling)} dangling internal links names no provision anywhere in the county code. -/",
          "theorem internal_dangling_absent : internalDangling.all (InDangling.absent code) = true := by",
          "  decide +kernel", "",
          "/-! Executable checks: counts, and stored keys against `keyOf`. -/", "",
          f"#guard code.length == {len(chapters)}",
          f"#guard (code.map (·.provisions.length)).foldl (· + ·) 0 == {n_prov}",
          f"#guard (sectionRefs.map List.length).foldl (· + ·) 0 == {n_sec}",
          f"#guard (chapterRefs.map List.length).foldl (· + ·) 0 == {n_chap}",
          f"#guard (internalRefs.map List.length).foldl (· + ·) 0 == {n_in}",
          "#guard code.all fun ch => ch.provisions.all fun p => p.key == keyOf p.name && p.lkey == keyOf p.label",
          "", "end TxLaw.Harris.Check", ""]
    (root / "TxLaw" / "Harris" / "Check.lean").write_text("\n".join(L))

    # ---- results
    heads = {
        "dangling-state-refs": ["chapter", "provision", "code", "target", "href", "link text"],
        "dangling-internal-refs": ["chapter", "provision", "target", "link text"],
        "link-defects": ["chapter", "provision", "href", "link text", "why"],
        "duplicate-anchors": ["anchor", "chapter:index ..."],
        "dangling-internal-by-label": ["chapter", "provision", "target anchor", "what its number names (chapter:anchor), if anything"],
    }
    for name, head in heads.items():
        with open(out_res / f"{name}.csv", "w", newline="") as fh:
            w = csv.writer(fh); w.writerow(head); w.writerows(rows[name])
    with open(out_res / "chapters.csv", "w", newline="") as fh:
        w = csv.writer(fh); w.writerow(["chapter", "title", "provisions", "sections", "paragraphs"])
        for num, title, provs in chapters:
            w.writerow([num, title, len(provs), sum(1 for p in provs if p.heading.startswith("Sec")),
                        sum(p.paras for p in provs)])
    counts = {
        "chapters": len(chapters), "provisions": n_prov,
        "paragraphs": sum(p.paras for _, _, ps in chapters for p in ps),
        "state_section_links": n_sec, "state_chapter_links": n_chap, "state_dangling": len(st_dangling),
        "internal_links": n_in, "internal_dangling": len(in_dangling),
        "link_defects": len(rows["link-defects"]), "duplicate_anchors": len(dups),
        "other_links_by_host": dict(hosts.most_common()),
    }
    (out_res / "counts.json").write_text(json.dumps(counts, indent=2) + "\n")
    print(json.dumps({k: v for k, v in counts.items() if k != "other_links_by_host"}, indent=1))


if __name__ == "__main__":
    main(pathlib.Path(sys.argv[1]).resolve())
