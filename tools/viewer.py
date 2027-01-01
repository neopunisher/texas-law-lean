#!/usr/bin/env python3
"""Build the text-to-Lean viewer: viewer/data/*.json, read by viewer/index.html.

    python3 -I tools/viewer.py .

For every rules block (TxLaw/Rules/**, TxLaw/Harris/Rules/**, TxLaw/Harris/Norms/*)
it writes one JSON file holding the block's Lean source, its declarations with
their line ranges, and the text of every passage the block cites, split into
paragraphs. Each declaration carries links to the paragraphs it formalizes.

Where the links come from, most precise first:

1. Harris Norms (`TxLaw/Harris/Norms/S01.lean`): each norm names a provision
   and its lines (`Src`), and the rules-block definitions that model it
   (`model`). Read from `data/derived/harris/norms.jsonl`, which
   `lake env lean tools/viewer/NormsDump.lean` writes. These are line-level.
2. Citations in a declaration's doc comment or body: "§ 42.092(c)",
   "§§ 30-8(b) and 30-9(a)(4)", "Sec 2e", "art. V § 2(b)", "Art. 2.12". The
   section is resolved against the block's own `cites` / `countyCites` /
   `houstonCites` lists, then the code its folder is named after; the
   subsection letters pick the paragraph.
3. The citation lists themselves link the whole section.

A citation is a pattern match on comments, so a link says "this declaration
mentions that passage", not that the kernel checked the pairing.
"""

import json
import re
import sys
from collections import defaultdict
from pathlib import Path

ROOT = Path(sys.argv[1] if len(sys.argv) > 1 else ".").resolve()
OUT = ROOT / "viewer" / "data"

# ---------------------------------------------------------------- code names

CODE_NAMES = {}
for m in re.finditer(r'\("(\w+)", "([^"]+)"\)', (ROOT / "tools" / "generate.py").read_text()):
    CODE_NAMES.setdefault(m.group(1), m.group(2))
CODE_NAMES.setdefault("CN", "Texas Constitution")
# Short names used in prose before "§": "Government Code § 311.021", "LG § 233.093".
CODE_BY_WORDS = {}
for abbr, name in CODE_NAMES.items():
    CODE_BY_WORDS[name.lower()] = abbr
    short = name.lower().replace(" code", "").strip()
    CODE_BY_WORDS.setdefault(short + " code", abbr)
CODE_BY_WORDS.update({
    "gov't code": "GV", "govt code": "GV", "tax code": "TX", "civ. prac. & rem. code": "CP",
    "code of criminal procedure": "CR", "ccp": "CR", "constitution": "CN", "family code": "FA",
})

SEC_WORD = {"CR": "Art.", "CN": "Art.", "CV": "Art."}
# the rules of court a block under Rules/Court/ lists in `courtCites`: how each is cited
COURT_RULES = {"TRCP": "Tex. R. Civ. P.", "TRAP": "Tex. R. App. P.", "TRE": "Tex. R. Evid.",
               "TRJA": "Tex. R. Jud. Admin.", "TDRPC": "Tex. Disciplinary R. Prof'l Conduct",
               "TRDP": "Tex. R. Disciplinary P.", "CJC": "Tex. Code Jud. Conduct, Canon",
               "BYPASS": "Tex. Parental Notification R.",
               "JUDGE_DISCIPLINE": "Tex. R. Removal or Retirement of Judges",
               "EFILE_CRIM": "Tex. R. Elec. Filing Crim. Cases"}


def code_title(code):
    return CODE_NAMES.get(code, code)


# ------------------------------------------------------------- source texts

_state_cache = {}


def state_sections(code):
    """label -> first record, for one code's text file."""
    if code not in _state_cache:
        path = ROOT / "data" / "derived" / "text" / f"{code}.jsonl"
        recs = {}
        if path.exists():
            for line in path.open():
                d = json.loads(line)
                recs.setdefault(d["label"], d)
        _state_cache[code] = recs
    return _state_cache[code]


MARK = re.compile(r"^\(([A-Za-z0-9]+(?:-[0-9A-Za-z]+)?)\)\s*")


def split_state(code, rec):
    """Paragraphs of a state section: [{path, depth, text}]. `path` is the list
    of subsection markers leading to it, e.g. ['c', '1']."""
    text = rec["text"]
    lines = text.split("\n")
    paras = []
    stack = []  # (indent, marker)
    label = rec["label"]
    for i, raw in enumerate(lines):
        if not raw.strip():
            continue
        indent = (len(raw) - len(raw.lstrip(" "))) // 2
        body = raw.strip()
        head = ""
        if i == 0 or re.match(r"^(Sec|Art)\.\s", body):
            # "Sec. 42.092. HEADING. (a) text": keep the heading apart.
            m = re.match(r"^((?:Sec|Art)\.\s+" + re.escape(label.split(".")[-1]) + r"\.?\s.*?\.)\s+(\(.*)$", body)
            if not m:
                m = re.match(r"^((?:Sec|Art)\.\s+\S+\s.*?\.)\s+(\([a-z0-9]+\)\s.*)$", body)
            if m:
                head, body = m.group(1), m.group(2)
        mm = MARK.match(body)
        if mm:
            while stack and stack[-1][0] >= indent:
                stack.pop()
            stack.append((indent, mm.group(1)))
            paras.append({"path": [m for _, m in stack], "depth": len(stack) - 1, "text": body, "head": head})
        else:
            paras.append({"path": [m for _, m in stack], "depth": max(len(stack) - 1, 0), "text": body,
                          "head": head, "cont": True})
    return paras


_harris = None


def harris():
    """(chap, name) -> record, plus label lookup."""
    global _harris
    if _harris is None:
        recs = {}
        for line in (ROOT / "data" / "derived" / "harris" / "text.jsonl").open():
            d = json.loads(line)
            recs[(d["chapter"], d["name"])] = d
        _harris = recs
    return _harris


_outline = None
LOCAL = re.compile(r"^(?:Sec(?:tion)?\.?\s+)?([IVXL]+|[A-Z]|\d+[A-Za-z]?(?:[.\-]\d+[A-Za-z]?)*|[A-Z]\d+)\b")


def outline():
    """Per chapter, the provisions in order with their local label ("VII", "A",
    "2e") and their parent's index: chap -> [(name, local, parent)]."""
    global _outline
    if _outline is None:
        rows = defaultdict(list)
        for rec in sorted(harris().values(), key=lambda r: (r["chapter"], r["index"])):
            rows[rec["chapter"]].append(rec)
        _outline = {}
        for chap, recs in rows.items():
            out, stack = [], []
            for i, r in enumerate(recs):
                while stack and recs[stack[-1]]["depth"] >= r["depth"]:
                    stack.pop()
                m = LOCAL.match(r["heading"])
                local = (r["label"] or (m.group(1) if m else "")).lower()
                out.append((r["name"], local, stack[-1] if stack else None))
                stack.append(i)
            _outline[chap] = out
    return _outline


def harris_line(rec, marks):
    """Line number in a provision's text where the subdivision `marks` begins."""
    lines = rec["text"].split("\n")
    start = 0
    found = None
    for mk in marks:
        pat = re.compile(r"^\s*(?:\(" + re.escape(mk) + r"\)|" + re.escape(mk) + r"[.)])\s", re.I)
        hit = next((k for k in range(start, len(lines)) if pat.match(lines[k])), None)
        if hit is None:
            break
        found = start = hit
    return None if found is None else found + 1


def split_harris(rec):
    out = []
    for k, line in enumerate(rec["text"].split("\n"), 1):
        if line.strip():
            out.append({"path": [f"L{k}"], "depth": 0, "text": line.strip(), "line": k})
    return out


_houston = None
H_SEC = re.compile(r"^Secs?\. (\d+-\d+(?:\.\d+)?)(?:[—-]\d+-\d+(?:\.\d+)?)?\.\s*(.*)$")


def houston():
    """Houston Code sections as reflowed paragraphs: label -> {heading, paras}."""
    global _houston
    if _houston is not None:
        return _houston
    lines = (ROOT / "data" / "derived" / "houston" / "code.txt").read_text().split("\n")
    secs = {}
    cur = None
    for line in lines:
        m = H_SEC.match(line)
        if m:
            cur = {"label": m.group(1), "heading": m.group(2), "lines": [], "inhead": not m.group(2).endswith(".")}
            secs.setdefault(m.group(1), cur)
            continue
        if cur is None:
            continue
        if cur["inhead"]:
            sep = "" if cur["heading"].endswith("-") or cur["heading"].endswith("—") else " "
            cur["heading"] = (cur["heading"].rstrip("-") if sep == "" and cur["heading"].endswith("-") else cur["heading"]) + sep + line.strip()
            cur["inhead"] = not line.strip().endswith(".")
            continue
        if re.match(r"^(CHAPTER|ARTICLE|DIVISION) ", line):
            cur = None
            continue
        cur["lines"].append(line)
    for s in secs.values():
        s["paras"] = reflow_houston(s.pop("lines"))
    _houston = secs
    return secs


def reflow_houston(lines):
    paras = []
    stack = []  # (class, marker)
    order = {"lower": 0, "digit": 1, "dot": 2, "roman": 3, "upper": 4}

    def klass(mk, prev):
        if re.fullmatch(r"\d+", mk):
            return "digit"
        if re.fullmatch(r"[ivx]+", mk) and prev and prev[-1][0] in ("digit", "dot", "roman"):
            return "roman"
        if re.fullmatch(r"[a-z]+", mk):
            return "lower"
        return "upper"

    for raw in lines:
        line = re.sub(r"\s*@@page \d+\s*", " ", raw).strip()
        if not line:
            continue
        m = re.match(r"^\(([A-Za-z0-9]+)\)\s*(.*)$", line) or re.match(r"^([a-z])\.\s*(.*)$", line)
        is_dot = bool(m) and not line.startswith("(")
        if m and (line.startswith("(") or is_dot) and not re.match(r"^\(Ord\.|^\(Code ", line):
            mk = m.group(1)
            k = "dot" if is_dot else klass(mk, stack)
            while stack and order[stack[-1][0]] >= order[k]:
                stack.pop()
            stack.append((k, mk))
            paras.append({"path": [s[1] for s in stack], "depth": len(stack) - 1,
                          "text": f"({mk})" if not is_dot else f"{mk}."})
            rest = m.group(2)
            if rest:
                paras[-1]["text"] += " " + rest
            continue
        if line.startswith("(Ord.") or line.startswith("(Code "):
            paras.append({"path": [], "depth": 0, "text": line, "note": True})
            continue
        if paras and not paras[-1].get("note"):
            t = paras[-1]["text"]
            if t.endswith("-") and line[:1].islower():
                paras[-1]["text"] = t[:-1] + line
            else:
                paras[-1]["text"] = t + " " + line
        else:
            paras.append({"path": [s[1] for s in stack], "depth": max(len(stack) - 1, 0), "text": line})
    return paras


# --------------------------------------------------------------- Lean files

DECL = re.compile(
    r"^(?:@\[[^\]]*\]\s*)?(?:(?:private|protected|noncomputable|partial|unsafe|nonrec)\s+)*"
    r"(def|theorem|lemma|abbrev|inductive|structure|instance|example|opaque|axiom|class)\b\s*([^\s:({\[]*)"
)
ITEM_START = re.compile(
    r"^(/--|/-!|@\[|#|namespace\b|end\b|open\b|section\b|set_option\b|variable\b|attribute\b|"
    r"(?:(?:private|protected|noncomputable|partial|unsafe|nonrec)\s+)*"
    r"(?:def|theorem|lemma|abbrev|inductive|structure|instance|example|opaque|axiom|class)\b)"
)


def parse_decls(src):
    """Top-level items of a Lean file: [{name, kind, start, end, doc}] (1-based lines)."""
    lines = src.split("\n")
    starts = []
    i = 0
    while i < len(lines):
        ln = lines[i]
        if ITEM_START.match(ln):
            starts.append(i)
            # skip to end of a comment block so its inner lines do not start items
            if ln.startswith("/-") and "-/" not in ln[2:]:
                j = i + 1
                while j < len(lines) and "-/" not in lines[j]:
                    j += 1
                i = j
        i += 1
    items = []
    ns = []
    for k, s in enumerate(starts):
        e = (starts[k + 1] if k + 1 < len(starts) else len(lines)) - 1
        while e > s and not lines[e].strip():
            e -= 1
        first = lines[s]
        if first.startswith("namespace "):
            ns.append(first.split()[1])
            continue
        if first.startswith("end ") and ns and first.split()[1] == ns[-1]:
            ns.pop()
            continue
        items.append({"s": s, "e": e, "ns": ".".join(ns)})
    # A doc comment belongs to the declaration after it.
    out = []
    pend = None
    for it in items:
        first = lines[it["s"]]
        if first.startswith("/--"):
            pend = it
            continue
        if first.startswith("@[") and not DECL.match(first):
            # attribute line on its own: belongs to the next declaration
            pend = pend or it
            continue
        m = DECL.match(first)
        if m:
            s = pend["s"] if pend else it["s"]
            name = m.group(2) or m.group(1)
            kind = m.group(1)
            out.append({"name": name, "kind": kind, "start": s + 1, "end": it["e"] + 1, "ns": it["ns"],
                        "full": (it["ns"] + "." + name) if it["ns"] and m.group(2) else name})
        elif first.startswith("/-!"):
            title = re.sub(r"^/-!\s*#*\s*", "", first).strip() or "Notes"
            if title.endswith("-/"):
                title = title[:-2].strip()
            out.append({"name": title[:80], "kind": "note", "start": it["s"] + 1, "end": it["e"] + 1,
                        "full": None})
        pend = None
    return out


CITE_PAIR = re.compile(r'\(\.([A-Z0-9_]+),\s*"([^"]+)"\)')
COUNTY_PAIR = re.compile(r'\((\d+),\s*"([^"]+)"\)')

LABEL = r"\d+[A-Za-z]?(?:[.\-]\d+[A-Za-z0-9]*)*(?:\.[A-Za-z]+\d*)?"
GROUPS = r"(?:\([A-Za-z0-9]+(?:-[0-9A-Za-z]+)?\))*"
LEAD = re.compile(
    r"(?:(?P<pre>[A-Za-z&.' ]{2,40}?)\s+)?(?P<kw>§§?|\bSecs?\.?(?=\s)|\bSections?\b|\bArts?\.(?=\s)|\bArticles?\b)\s*"
)
ITEM = re.compile(rf"(?P<lab>{LABEL})(?P<grp>{GROUPS})")
CONT = re.compile(r"\s*(?:,|;|\band\b|\bor\b|\bto\b|\bthrough\b|–|—|-)\s*(?:and\s+|or\s+)?")
ROMAN_ART = re.compile(r"\bart(?:icle)?\.?\s+([IVXL]+)\s*,?\s*(§§?)\s*")
HARRIS_CHAIN = re.compile(
    r"(?:\b(?:Art(?:icle)?s?\.?|Sec(?:tion)?s?\.?|Subsection|Part)|§§?)\s*"
    r"([IVXL]+|[A-Z]|\d+[A-Za-z]?(?:[.\-]\d+[A-Za-z]?)*)((?:\([A-Za-z0-9]+(?:-\d+)?\))*)")

BARE = re.compile(r"(?<![\w)\]])\(([a-z](?:-\d+)?)\)(?:\([A-Za-z0-9]+(?:-\d+)?\))*")

ROMAN = {"I": 1, "V": 5, "X": 10, "L": 50}


def roman(s):
    total, prev = 0, 0
    for ch in reversed(s):
        v = ROMAN[ch]
        total = total - v if v < prev else total + v
        prev = max(prev, v)
    return total


def groups(g):
    return re.findall(r"\(([A-Za-z0-9]+(?:-[0-9A-Za-z]+)?)\)", g)


def find_citations(text):
    """Yield (prefix words, label, [subsection path]) for every citation in text."""
    # Constitution: "art. V § 2(b)", "art. III §§ 6–7".
    for m in ROMAN_ART.finditer(text):
        art = roman(m.group(1))
        pos = m.end()
        while True:
            im = re.compile(rf"(\d+[a-z]?)({GROUPS})").match(text, pos)
            if not im:
                break
            path = groups(im.group(2))
            yield ("constitution", f"{art}.{im.group(1)}", path)
            pos = im.end()
            cm = CONT.match(text, pos)
            if not cm or not re.match(r"\d", text[cm.end():cm.end() + 1]):
                break
            pos = cm.end()
    for m in LEAD.finditer(text):
        pre = (m.group("pre") or "").strip().lower()
        pos = m.end()
        im = ITEM.match(text, pos)
        if not im:
            continue
        if re.match(r"\s*of\s+(?:this\s+)?article\b", text[im.end():im.end() + 20]) and ROMAN_ART.search(text[max(0, m.start() - 30):m.start() + 5]):
            continue
        lab, path = im.group("lab"), groups(im.group("grp"))
        yield (pre, lab, path)
        pos = im.end()
        while True:
            cm = CONT.match(text, pos)
            if not cm:
                break
            nxt = cm.end()
            im2 = ITEM.match(text, nxt)
            if im2 and re.match(r"\d", text[nxt]):
                lab2 = im2.group("lab")
                # "§ 30-8(b) and 30-9" but not "§ 12.21(1) and 5 years"
                if not (("." in lab and "." in lab2) or ("-" in lab and "-" in lab2) or lab2[:1].isdigit() and len(lab2) == len(lab)):
                    break
                lab, path = lab2, groups(im2.group("grp"))
                yield (pre, lab, path)
                pos = im2.end()
                continue
            gm = re.compile(GROUPS).match(text, nxt)
            if gm and gm.group(0):
                new = groups(gm.group(0))
                path = path[: max(len(path) - len(new), 0)] + new
                yield (pre, lab, path)
                pos = gm.end()
                continue
            break


def code_from_prefix(pre):
    if not pre:
        return None
    pre = pre.strip().lower().rstrip(",")
    words = pre.split()
    if words and words[-1].upper() in CODE_NAMES and words[-1].isalpha() and len(words[-1]) <= 3:
        return words[-1].upper()
    for n in range(min(len(words), 6), 0, -1):
        cand = " ".join(words[-n:])
        if cand in CODE_BY_WORDS:
            return CODE_BY_WORDS[cand]
    return None


# --------------------------------------------------------------- the build

class Block:
    def __init__(self, path):
        self.path = path
        self.rel = path.relative_to(ROOT / "TxLaw").with_suffix("").as_posix()
        self.src = path.read_text()
        self.decls = parse_decls(self.src)
        self.passages = {}  # key -> passage dict
        self.links = defaultdict(set)  # decl index -> set of (key, pathstr)
        self.note_ctx = []
        m = re.search(r"^#\s+(.+)$", self.src, re.M)
        self.title = m.group(1).strip() if m else self.rel.split("/")[-1]
        parts = self.rel.split("/")
        self.kind = "harris" if parts[0] == "Harris" else ("houston" if "Houston" in parts else "state")
        self.dir_code = parts[1] if self.kind == "state" and len(parts) > 2 and parts[1] in CODE_NAMES else None
        if self.rel == "Rules/Theft":
            self.dir_code = "PE"
        self.state_cites = defaultdict(set)  # label -> codes
        for c, l in CITE_PAIR.findall(self.src):
            self.state_cites[l].add(c)
        self.county = []
        m = re.search(r"def countyCites\b[^=]*:=\s*\[(.*?)\]\s*$", self.src, re.S | re.M)
        if m:
            self.county = [(int(c), n) for c, n in COUNTY_PAIR.findall(m.group(1))]
        m = re.search(r"def items\b[^=]*:=\s*\[(.*?)\]\s*$", self.src, re.S | re.M)
        if m and self.rel.startswith("Harris/Norms/"):
            self.county += [(int(c), n) for c, n in COUNTY_PAIR.findall(m.group(1))]
        self.houston_cites = []
        m = re.search(r"def houstonCites\b[^=]*:=\s*\[(.*?)\]", self.src, re.S)
        if m:
            self.houston_cites = re.findall(r'"([^"]+)"', m.group(1))
        H = harris()
        self.county_heads = {}
        for c, n in self.county:
            rec = H.get((c, n))
            if rec:
                head = re.sub(r"^(?:Sec(?:tion)?\.?\s+)?[\w.\-]*\d[\w.\-]*\s+", "", rec["heading"]).strip().lower()
                head = re.sub(r"\s*\(.*\)$", "", head)
                words = head.split()
                # the last words of the heading: "Evaluation Committee Composition" -> "composition"
                self.county_heads[(c, n)] = [" ".join(words[-k:]) for k in range(1, len(words) + 1)]
        self.county_by_label = defaultdict(list)
        for c, n in self.county:
            rec = H.get((c, n))
            if rec:
                self.county_by_label[rec["label"].lower()].append((c, n))

    # passages -------------------------------------------------------------

    def add_state(self, code, label):
        key = f"{code}:{label}"
        if key in self.passages:
            return key
        rec = state_sections(code).get(label)
        if not rec:
            return None
        word = SEC_WORD.get(code, "§")
        if code in COURT_RULES:
            cite = f"{COURT_RULES[code]} {label}"
        elif code == "CN":
            a, s = label.split(".", 1)
            cite = f"Tex. Const. art. {a}, § {s}"
        else:
            cite = f"{code_title(code)} {word} {label}"
        self.passages[key] = {"key": key, "cite": cite, "heading": rec.get("heading", ""),
                              "source": rec.get("source", ""), "paras": split_state(code, rec),
                              "order": (0, code, label)}
        return key

    def add_county(self, chap, name):
        key = f"HC{chap}:{name}"
        if key in self.passages:
            return key
        rec = harris().get((chap, name))
        if not rec:
            return None
        lab = rec["label"]
        if lab and rec["heading"].lower().startswith(("sec ", "sec. ", "section ")):
            lab = "Sec " + lab
        self.passages[key] = {"key": key, "cite": f"Harris County Code ch. {chap}, {lab or rec['heading']}",
                              "heading": rec["heading"], "paras": split_harris(rec),
                              "order": (1, chap, rec["index"])}
        return key

    def add_houston(self, label):
        key = f"HOU:{label}"
        if key in self.passages:
            return key
        rec = houston().get(label)
        if not rec:
            return None
        a, b = label.split("-", 1)
        self.passages[key] = {"key": key, "cite": f"Houston Code of Ordinances § {label}",
                              "heading": rec["heading"].rstrip("."), "paras": rec["paras"],
                              "order": (2, int(a), float(b) if re.fullmatch(r"[\d.]+", b) else 0)}
        return key

    # links ----------------------------------------------------------------

    def resolve(self, pre, label, path):
        """-> passage key or None."""
        if pre == "constitution":
            return self.add_state("CN", label)
        code = code_from_prefix(pre)
        if self.kind == "harris" and not code:
            hits = self.county_by_label.get(label.lower())
            if hits:
                return [self.add_county(*h) for h in hits]
        if re.fullmatch(r"\d+-\d+(?:\.\d+)?", label) and (self.kind == "houston" or label in self.houston_cites):
            return self.add_houston(label)
        if code:
            return self.add_state(code, label)
        codes = self.state_cites.get(label)
        if codes:
            return [self.add_state(c, label) for c in sorted(codes)]
        if self.dir_code and label in state_sections(self.dir_code):
            return self.add_state(self.dir_code, label)
        return None

    def context_for(self, d):
        """The section a declaration's bare "(c)" means: its namespace (`S42092`)
        or the section the last note before it is about."""
        last = (d.get("ns") or "").split(".")[-1]
        m = re.fullmatch(r"(?:S|Sec|Art|A)_?(\d[\w]*)", last)
        if m:
            digits = m.group(1).replace("_", "")
            cands = set(self.state_cites)
            if self.dir_code:
                cands |= set(state_sections(self.dir_code))
            hits = [l for l in cands if l.replace(".", "").replace("-", "") == digits]
            if len(hits) == 1:
                k = self.resolve("", hits[0], [])
                if k:
                    return k if isinstance(k, list) else [k]
        return self.note_ctx

    def link_bare(self, idx, doc, ctx):
        spans = [(m.start(), m.end()) for m in re.finditer(
            r"(?:§§?|\bSecs?\.?|\bSections?|\bArts?\.|\bArticles?)\s*[\w.\-]+(?:\([\w\-]+\))*", doc)]
        for m in BARE.finditer(doc):
            if any(a <= m.start() < b for a, b in spans):
                continue
            path = groups(m.group(0))
            for k in ctx:
                self.links[idx].add((k, "/".join(path)))

    def link_text(self, idx, text):
        for pre, label, path in find_citations(text):
            if self.kind == "harris" and not code_from_prefix(pre) and self.county_by_label.get(label.lower()):
                continue  # county citations are walked by county_chain below
            keys = self.resolve(pre, label, path)
            if not keys:
                continue
            for k in keys if isinstance(keys, list) else [keys]:
                if k:
                    self.links[idx].add((k, "/".join(path)))
        if self.kind == "harris":
            for m in HARRIS_CHAIN.finditer(text):
                for key, lp in self.county_chain([m.group(1)] + groups(m.group(2))):
                    self.links[idx].add((key, lp))
            # Bare "2.01" naming a provision the block cites.
            for m in re.finditer(r"(?<![\w.§])(\d+\.\d+[A-Za-z]?)(?![\w.])", text):
                for h in self.county_by_label.get(m.group(1).lower(), []):
                    k = self.add_county(*h)
                    if k:
                        self.links[idx].add((k, ""))
            # "the Composition clause", "the Competitive Range clause".
            low = text.lower()
            for (c, n), heads in self.county_heads.items():
                if any(re.search(r"\bthe " + re.escape(h) + r" (?:clause|section|provision|paragraph|table|rule)s?\b", low)
                       for h in heads if h):
                    k = self.add_county(c, n)
                    if k:
                        self.links[idx].add((k, ""))

    def county_chain(self, chain):
        """["VII", "A", "2"] -> [(passage key, "L<n>" or "")]: walk the outline of
        the block's chapters from the article down; what is left picks a line."""
        chaps = sorted({c for c, _ in self.county})
        cited = set(self.county)
        best = []
        for chap in chaps:
            rows = outline().get(chap, [])
            children = defaultdict(list)
            for i, (_, _, par) in enumerate(rows):
                children[par].append(i)

            def below(i):
                out, todo = [], list(children[i])
                while todo:
                    j = todo.pop(0)
                    out.append(j)
                    todo.extend(children[j])
                return out

            for i, (name, local, _) in enumerate(rows):
                if local != chain[0].lower():
                    continue
                at, rest = i, chain[1:]
                while rest:
                    nxt = [j for j in below(at) if rows[j][1] == rest[0].lower()]
                    if not nxt:
                        break
                    at, rest = nxt[0], rest[1:]
                sub = {(chap, rows[j][0]) for j in [at] + below(at)}
                score = (len(chain) - len(rest), bool(sub & cited))
                best.append((score, chap, rows[at][0], rest))
        if not best:
            return []
        top = max(b[0] for b in best)
        if top[0] == 1 and not top[1]:
            return []  # a bare "A" or "II" that nothing the block cites contains
        out = []
        for score, chap, name, rest in best:
            if score != top:
                continue
            k = self.add_county(chap, name)
            if not k:
                continue
            ln = harris_line(harris()[(chap, name)], rest) if rest else None
            out.append((k, f"L{ln}" if ln else ""))
        return out[:3]

    def build(self, norm_links):
        lines = self.src.split("\n")
        for i, d in enumerate(self.decls):
            body = "\n".join(lines[d["start"] - 1:d["end"]])
            if d["name"] in ("cites", "courtCites", "countyCites", "houstonCites", "items"):
                for c, l in CITE_PAIR.findall(body):
                    k = self.add_state(c, l)
                    if k:
                        self.links[i].add((k, ""))
                if d["name"] in ("countyCites", "items"):
                    for c, n in COUNTY_PAIR.findall(body):
                        k = self.add_county(int(c), n)
                        if k:
                            self.links[i].add((k, ""))
                for l in self.houston_cites if d["name"] == "houstonCites" else []:
                    k = self.add_houston(l)
                    if k:
                        self.links[i].add((k, ""))
                continue
            if d["kind"] == "note":
                found = {k for pre, l, p in find_citations(body) for k in
                         (lambda r: r if isinstance(r, list) else [r])(self.resolve(pre, l, p)) if k}
                if len(found) == 1:
                    self.note_ctx = list(found)
                elif d["name"].startswith("#") or re.match(r"^\d+\.", d["name"]) or found:
                    self.note_ctx = list(found) if len(found) == 1 else self.note_ctx
            self.link_text(i, body)
            if d["kind"] != "note" and self.kind != "harris":
                ctx = self.context_for(d)
                if ctx:
                    docs = "\n".join(re.findall(r"/--(.*?)-/", body, re.S) + re.findall(r"--(.*)$", body, re.M))
                    self.link_bare(i, docs, ctx)
            for chap, name, ln in norm_links.get(d["full"], ()):
                k = self.add_county(chap, name)
                if k:
                    self.links[i].add((k, f"L{ln}" if ln else ""))
        # Every county provision the block cites is shown, linked or not.
        for c, n in self.county:
            self.add_county(c, n)
        for l in self.houston_cites:
            self.add_houston(l)

    def norms_build(self, norms):
        """For the Norms shard: one pseudo-declaration per norm entry."""
        lines = self.src.split("\n")
        extra = []
        for n in norms:
            pat = re.compile(r'(?:id := |def2 |\b\w+ )"' + re.escape(n["id"]) + '"')
            at = next((i for i, l in enumerate(lines) if pat.search(l)), None)
            if at is None:
                continue
            extra.append((at, n))
        extra.sort(key=lambda t: t[0])
        ends = [t[0] for t in extra[1:]] + [None]
        for (at, n), nxt in zip(extra, ends):
            end = at
            # a norm ends at the line before the next norm, or at a blank or a closing "]"
            while end + 1 < len(lines) and (nxt is None or end + 1 < nxt):
                l = lines[end + 1]
                if not l.strip() or l.startswith("def ") or l.lstrip().startswith("--") or l.startswith("/-"):
                    break
                end += 1
            idx = len(self.decls)
            kind = n["kind"].split(".")[-1]
            self.decls.append({"name": n["id"], "kind": "norm:" + kind, "start": at + 1, "end": end + 1,
                               "full": None, "act": n["act"], "term": n["term"], "model": n["model"]})
            k = self.add_county(n["chap"], n["name"])
            if k:
                if n["lines"]:
                    for ln in n["lines"]:
                        self.links[idx].add((k, f"L{ln}"))
                else:
                    self.links[idx].add((k, ""))

    def json(self):
        decls = []
        for i, d in enumerate(self.decls):
            dd = {k: v for k, v in d.items() if v not in (None, "", []) and k != "ns"}
            dd["links"] = sorted([list(t) for t in self.links.get(i, ())])
            decls.append(dd)
        decls.sort(key=lambda d: d["start"])
        nat = lambda v: [(0, int(t), "") if t.isdigit() else (1, 0, t) for t in re.findall(r"\d+|\D+", str(v))]
        passages = sorted(self.passages.values(), key=lambda p: [nat(x) for x in p["order"]])
        for p in passages:
            p.pop("order", None)
        return {"id": self.rel, "title": self.title, "file": f"TxLaw/{self.rel}.lean",
                "kind": self.kind, "code": self.dir_code, "lean": self.src,
                "decls": decls, "passages": passages}


def load_norms():
    p = ROOT / "data" / "derived" / "harris" / "norms.jsonl"
    if not p.exists():
        return []
    return [json.loads(l) for l in p.open() if l.strip().startswith("{")]


def main():
    norms = load_norms()
    norm_links = defaultdict(list)  # rules-block decl full name -> [(chap, name, line)]
    for n in norms:
        for m in n["model"]:
            for ln in n["lines"] or [0]:
                norm_links[m].append((n["chap"], n["name"], ln))
    files = sorted((ROOT / "TxLaw" / "Rules").rglob("*.lean")) + \
        sorted((ROOT / "TxLaw" / "Harris" / "Rules").glob("*.lean")) + \
        sorted((ROOT / "TxLaw" / "Harris" / "Norms").glob("*.lean"))
    files = [f for f in files if f.name != "Core.lean"]
    (OUT / "blocks").mkdir(parents=True, exist_ok=True)
    for old in (OUT / "blocks").glob("*.json"):
        old.unlink()
    index = []
    by_passage = defaultdict(list)
    for f in files:
        b = Block(f)
        b.build(norm_links)
        if b.rel.startswith("Harris/Norms/"):
            b.norms_build([n for n in norms if n["shard"] == f.stem])
        data = b.json()
        if not data["passages"]:
            print(f"no passages: {b.rel}", file=sys.stderr)
        fname = b.rel.replace("/", "__") + ".json"
        (OUT / "blocks" / fname).write_text(json.dumps(data, ensure_ascii=False, separators=(",", ":")))
        linked = sum(1 for d in data["decls"] if d["links"])
        group = ("Harris County" if b.kind == "harris" else "City of Houston" if b.kind == "houston"
                 else code_title(b.dir_code) if b.dir_code else "Texas")
        if b.rel.startswith("Harris/Norms/"):
            group = "Harris County norms"
        index.append({"id": b.rel, "file": fname, "title": b.title, "group": group,
                      "decls": len(data["decls"]), "linked": linked,
                      "passages": [[p["key"], p["cite"], p["heading"]] for p in data["passages"]]})
        for p in data["passages"]:
            by_passage[p["key"]].append(b.rel)
    ent = ROOT / "data" / "derived" / "entities.json"
    if ent.exists():  # stubs from TxLaw/Entities.lean, for the viewer's links
        (OUT / "entities.json").write_text(json.dumps(json.loads(ent.read_text()), separators=(",", ":")))
    (OUT / "index.json").write_text(json.dumps({"blocks": index}, ensure_ascii=False, separators=(",", ":")))
    n_links = sum(i["linked"] for i in index)
    print(f"{len(index)} blocks, {len(by_passage)} passages, {n_links} linked declarations -> {OUT}")


if __name__ == "__main__":
    main()
