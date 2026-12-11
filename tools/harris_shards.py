#!/usr/bin/env python3
"""Shards of the Harris County Code for formalization into norms.

    python3 -I tools/harris_shards.py <root> build          write data/harris/norms/shards.json
    python3 -I tools/harris_shards.py <root> show S05       print the shard's text, line-numbered
    python3 -I tools/harris_shards.py <root> show S05 --dups   ... with duplicate-cluster notes
    python3 -I tools/harris_shards.py <root> lean S05       print the Lean `shard` list for the shard
    python3 -I tools/harris_shards.py <root> prov 28 X_Freeway_Towing   print one provision (any status)
    python3 -I tools/harris_shards.py <root> lines          write TxLaw/Harris/Lines.lean (line table)

A shard is a run of `encoded` provisions (results/harris/coverage.csv) in
document order, about MIN..MAX characters of text, never splitting a
provision. Breaks are put at regulation boundaries (a new chapter, a new
`Subchapter_...` heading, or a change of rules-block family) when that keeps
the shard in range; a regulation longer than MAX is cut at provision
boundaries into near-equal parts.

Lines are numbered from 1: line k of a provision is `text.split("\\n")[k-1]`
in data/derived/harris/text.jsonl. `Src.lines` in Lean uses these numbers.
"""
import collections
import csv
import json
import pathlib
import re
import sys

MIN, TARGET, MAX = 55_000, 70_000, 82_000


def load(root):
    rows = [json.loads(l) for l in open(root / "data/derived/harris/text.jsonl", encoding="utf-8")]
    cov = {}
    with open(root / "results/harris/coverage.csv", encoding="utf-8") as fh:
        for r in csv.DictReader(fh):
            cov[(int(r["chapter"]), r["name"])] = r
    return rows, cov


def family(note):
    """Rules-block family: 'Alarms2' -> 'Alarms', 'BusinessTowStorage Towing' -> 'BusinessTowStorage'."""
    first = note.split()[0] if note else ""
    return re.sub(r"\d+$", "", first)


def lines_of(text):
    return text.split("\n") if text else []


def build(root):
    rows, cov = load(root)
    chapter_title = {}
    sub = {}
    items = []  # encoded provisions in order
    for r in rows:
        ch = r["chapter"]
        if r["index"] == 0:
            chapter_title[ch] = r["heading"]
            sub[ch] = ""
        if r["name"].startswith("Subchapter"):
            sub[ch] = r["heading"]
        c = cov[(ch, r["name"])]
        if c["status"] != "encoded":
            continue
        items.append({"chapter": ch, "name": r["name"], "chars": len(r["text"]),
                      "lines": len(lines_of(r["text"])), "blocks": c["note"].split(),
                      "reg": (ch, sub[ch]), "fam": (ch, sub[ch], family(c["note"]))})
    # segments: maximal runs with the same regulation key (chapter, subchapter, family)
    segs = []
    for it in items:
        if segs and segs[-1][0] == it["fam"]:
            segs[-1][1].append(it)
        else:
            segs.append((it["fam"], [it]))
    # merge consecutive segments of the same (chapter, subchapter) when interleaved families
    # alternate (Alarms/Alarms2 collapse already; OSSF/OnSiteSewage alternate within 42B)
    regs = []
    for key, its in segs:
        if regs and regs[-1][0] == key[:2] and (sum(i["chars"] for i in its) < 15_000
                                                or sum(i["chars"] for i in regs[-1][1]) < 15_000):
            regs[-1][1].extend(its)
        else:
            regs.append((key[:2], list(its)))

    def size(xs):
        return sum(i["chars"] for i in xs)

    def cut(its):
        """Split a long run into near-equal parts no larger than MAX where possible."""
        total = size(its)
        n = max(1, -(-total // TARGET))
        while n > 1 and total / n < MIN * 0.8:
            n -= 1
        want = total / n
        parts, cur = [], []
        for it in its:
            if cur and size(cur) + it["chars"] > MAX:
                parts.append(cur)
                cur = []
            cur.append(it)
            if size(cur) >= want and len(parts) < n - 1:
                parts.append(cur)
                cur = []
        if cur:
            parts.append(cur)
        return parts

    shards, cur = [], []
    for key, its in regs:
        s = size(its)
        if size(cur) + s <= MAX:
            cur.extend(its)
            continue
        if size(cur) >= MIN:
            shards.append(cur)
            cur = []
        if size(cur) + s <= MAX:
            cur.extend(its)
            continue
        # too long for the current shard: fill the current one, then cut the rest
        rest = list(its)
        while rest and size(cur) + rest[0]["chars"] <= TARGET and size(cur) > 0:
            cur.append(rest.pop(0))
        if cur:
            shards.append(cur)
            cur = []
        parts = cut(rest)
        for p in parts[:-1]:
            shards.append(p)
        cur = parts[-1] if parts else []
    if cur:
        if shards and size(cur) < MIN * 0.5 and size(shards[-1]) + size(cur) <= MAX * 1.1:
            shards[-1].extend(cur)
        else:
            shards.append(cur)

    # dedup clusters and where their members landed
    dups_path = root / "data/harris/norms/dups.json"
    dups = json.loads(dups_path.read_text(encoding="utf-8")) if dups_path.exists() else {"clusters": []}
    where = {}
    for k, sh in enumerate(shards, start=1):
        for it in sh:
            where[(it["chapter"], it["name"])] = f"S{k:02d}"

    out = []
    for k, sh in enumerate(shards, start=1):
        sid = f"S{k:02d}"
        chs = []
        for it in sh:
            if it["chapter"] not in chs:
                chs.append(it["chapter"])
        regs_in = []
        for it in sh:
            lab = it["reg"][1] or chapter_title[it["chapter"]]
            if lab not in regs_in:
                regs_in.append(lab)
        blocks = []
        for it in sh:
            for b in it["blocks"]:
                if b not in blocks:
                    blocks.append(b)
        label = " | ".join(f"Ch {c}" for c in chs) + ": " + "; ".join(regs_in) + " [blocks: " + ", ".join(blocks) + "]"
        clusters = sorted({c["id"] for c in dups["clusters"]
                           for m in c["members"] if where.get((m["chapter"], m["name"])) == sid})
        out.append({"id": sid, "label": label, "chapters": chs, "blocks": blocks,
                    "chars": size(sh), "provisions": len(sh),
                    "lines": sum(i["lines"] for i in sh),
                    "dup_clusters": clusters,
                    "items": [[i["chapter"], i["name"]] for i in sh]})
    split = []
    for c in dups["clusters"]:
        ss = sorted({where[(m["chapter"], m["name"])] for m in c["members"] if (m["chapter"], m["name"]) in where})
        if len(ss) > 1:
            split.append({"cluster": c["id"], "shards": ss})
    result = {
        "params": {"min_chars": MIN, "target_chars": TARGET, "max_chars": MAX},
        "status_included": "encoded",
        "total_provisions": len(items),
        "total_chars": sum(i["chars"] for i in items),
        "line_numbering": "1-based index into text.split('\\n') of data/derived/harris/text.jsonl",
        "clusters_across_shards": split,
        "shards": out,
    }
    path = root / "data/harris/norms/shards.json"
    path.write_text(json.dumps(result, indent=1, ensure_ascii=False) + "\n", encoding="utf-8")
    for s in out:
        print(s["id"], s["chars"], s["provisions"], s["label"][:150])
    print("shards:", len(out), "provisions:", len(items), "chars:", result["total_chars"],
          "clusters across shards:", len(split))


def shard_items(root, sid):
    data = json.loads((root / "data/harris/norms/shards.json").read_text(encoding="utf-8"))
    for s in data["shards"]:
        if s["id"] == sid:
            return s
    raise SystemExit(f"no shard {sid}")


def dup_notes(root):
    path = root / "data/harris/norms/dups.json"
    if not path.exists():
        return {}
    d = json.loads(path.read_text(encoding="utf-8"))
    notes = collections.defaultdict(list)
    for c in d["clusters"]:
        can = c["canonical"]
        for m in c["members"]:
            key = (m["chapter"], m["name"])
            where = f" line {m['line']}" if "line" in m else ""
            canw = f" line {can['line']}" if "line" in can else ""
            if m["chapter"] == can["chapter"] and m["name"] == can["name"] and m.get("line") == can.get("line"):
                others = [f"({x['chapter']}, {x['name']}" + (f" line {x['line']}" if 'line' in x else "") + ")"
                          for x in c["members"] if x is not m]
                notes[key].append(f"{c['id']} {c['level']}{where}: CANONICAL; duplicates: " + ", ".join(others))
            else:
                kind = "IDENTICAL -> SameAs" if m.get("identical") else "DIFFERING -> formalize in full, state differences"
                diff = f"; diff: {m['diff']}" if m.get("diff") else ""
                notes[key].append(f"{c['id']} {c['level']}{where}: {kind}; canonical ({can['chapter']}, {can['name']}{canw}){diff}")
        if c["level"] == "provision":
            pass
    for r in d.get("containments", []):
        notes[(r["part"]["chapter"], r["part"]["name"])].append(
            f"containment: text reprinted inside ({r['inside']['chapter']}, {r['inside']['name']})")
        notes[(r["inside"]["chapter"], r["inside"]["name"])].append(
            f"containment: reprints the text of ({r['part']['chapter']}, {r['part']['name']})")
    return notes


def show(root, sid, with_dups):
    s = shard_items(root, sid)
    rows, cov = load(root)
    byname = {(r["chapter"], r["name"]): r for r in rows}
    notes = dup_notes(root) if with_dups else {}
    print(f"# {s['id']}: {s['label']}\n# {s['provisions']} provisions, {s['chars']} chars\n")
    for ch, name in s["items"]:
        print_prov(byname[(ch, name)], cov, notes)


def print_prov(r, cov, notes):
    c = cov[(r["chapter"], r["name"])]
    print(f"=== ({r['chapter']}, \"{r['name']}\")  heading: {r['heading']}  [{c['status']}: {c['note']}]")
    for n in notes.get((r["chapter"], r["name"]), []):
        print(f"  !! {n}")
    for k, ln in enumerate(lines_of(r["text"]), start=1):
        print(f"{k:4d}| {ln}")
    print()


def lean_str(s):
    return '"' + s.replace("\\", "\\\\").replace('"', '\\"') + '"'


def lean(root, sid):
    s = shard_items(root, sid)
    print(f"/-- The provisions of shard {sid}, as (chapter, anchor name). Generated by\n"
          f"`python3 -I tools/harris_shards.py . lean {sid}`; do not edit. -/")
    print("def items : List (Nat × String) := [")
    body = [f"  ({ch}, {lean_str(name)})" for ch, name in s["items"]]
    print(",\n".join(body) + "]")


FOOTER = {"×", "session timeout...", "ok",
          "please save all of your changes, then refresh your page to refresh your session"}
FOOTER_RE = re.compile(r"^(your session will timeout in .*|all content maintained by harris county.*)$", re.I)


def is_blank(line):
    s = line.strip()
    return not s or s.lower() in FOOTER or bool(FOOTER_RE.match(s))


def write_lines(root):
    rows, _ = load(root)
    out = ["-- Generated by tools/harris_shards.py (lines). Do not edit.",
           "import TxLaw.Harris.Code", "",
           "/-!",
           "# Line table of the Harris County Code",
           "",
           "For every provision of `TxLaw.Harris.code`, in printed order: its chapter, anchor",
           "name, how many lines its text has (line k is `text.split(\"\\n\")[k-1]` in",
           "`data/derived/harris/text.jsonl`), and which lines are blank or the site's",
           "session-timeout footer. `TxLaw.Harris.Norm` uses it to check `Src.lines`.",
           "-/", "",
           "set_option maxRecDepth 100000", "",
           "namespace TxLaw.Harris", "",
           "structure LineInfo where",
           "  chap : Nat",
           "  name : String",
           "  lines : Nat",
           "  /-- Blank lines and footer lines: nothing to formalize. -/",
           "  blank : List Nat",
           "  deriving Repr", "",
           "def lineTable : List LineInfo := ["]
    body = []
    for r in rows:
        ls = lines_of(r["text"])
        blanks = [k for k, ln in enumerate(ls, start=1) if is_blank(ln)]
        body.append(f"  ⟨{r['chapter']}, {lean_str(r['name'])}, {len(ls)}, [{', '.join(map(str, blanks))}]⟩")
    out.append(",\n".join(body) + "]")
    out += ["",
            "-- The table lists exactly the provisions of the code, in order (checked by",
            "-- evaluation: `keyOf` on 2,560 names is too slow for the kernel).",
            "#guard (lineTable.map fun i => (i.chap, keyOf i.name)) ==",
            "    code.flatMap (fun ch => ch.provisions.map fun p => (ch.num, p.key))", "",
            "end TxLaw.Harris", ""]
    (root / "TxLaw/Harris/Lines.lean").write_text("\n".join(out), encoding="utf-8")
    print("wrote TxLaw/Harris/Lines.lean:", len(rows), "provisions")


def main(argv):
    if len(argv) < 3:
        print(__doc__)
        return 2
    root = pathlib.Path(argv[1])
    cmd = argv[2]
    if cmd == "build":
        build(root)
    elif cmd == "show":
        show(root, argv[3], "--dups" in argv)
    elif cmd == "lean":
        lean(root, argv[3])
    elif cmd == "lines":
        write_lines(root)
    elif cmd == "prov":
        rows, cov = load(root)
        for r in rows:
            if r["chapter"] == int(argv[3]) and r["name"] == argv[4]:
                print_prov(r, cov, dup_notes(root))
    else:
        print(__doc__)
        return 2
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
