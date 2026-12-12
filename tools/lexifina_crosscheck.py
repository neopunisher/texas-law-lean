#!/usr/bin/env python3
"""Check Lexifina's Texas reference faults against the official text.

    curl -fL -o data/raw/lexifina/tx-faults.csv --create-dirs \\
      https://raw.githubusercontent.com/lexifina/lean-us-law/main/results/states/tx/faults.csv
    python3 -I tools/subsection_refs.py .          # first: this reads its output
    python3 -I tools/lexifina_crosscheck.py . [<root that holds data/raw>]

Writes results/lexifina-crosscheck.csv, one row per fault of their `reference`
family, with a verdict:

    confirmed      the official text shows the fault
    wrong          the official text has what they say it lacks (quoted)
    not decidable  the statutes alone do not settle it

Where a row names a lettered or numbered part, the verdict is computed from the
HTML: the part is missing or repealed (confirmed) or printed (wrong). Every
such row, and every row below in JUDGED, was also read by a person or model
against the section on 2026-12-11. JUDGED holds the rows a computation cannot
decide. Their file is data from outside: it is only read as text.
"""
import collections
import csv
import hashlib
import importlib.util
import pathlib
import re
import sys

HERE = pathlib.Path(__file__).resolve().parent


def load(name):
    spec = importlib.util.spec_from_file_location(name, HERE / f"{name}.py")
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


generate, citations, subsection = load("generate"), load("citations"), load("subsection_refs")

# The snapshot the judgments below were made on.
SHA256 = "1a31a9988ee02dc1af06b2e9068b0adc8d48fab39ec49b2f3e85d12b5ecef7e8"

CODES = {
    "tag": "AG", "tal": "AL", "tbc": "BC", "tbo": "BO", "tcp": "CP", "tcr": "CR", "tcv": "CV", "ted": "ED",
    "tel": "EL", "tes": "ES", "tfa": "FA", "tfi": "FI", "tgv": "GV", "ths": "HS", "thr": "HR", "tin": "IN",
    "ti1": "I1", "tla": "LA", "tlg": "LG", "tnr": "NR", "toc": "OC", "tpe": "PE", "tpr": "PR", "tpw": "PW",
    "tsd": "SD", "ttn": "TN", "ttx": "TX", "tut": "UT", "twa": "WA", "twl": "WL",
}

Y, N, U = "confirmed", "wrong", "not decidable"
AGENCY = "Rests on a fact about the agency that the statutes do not state."
# (citing code, citing section, their words) -> verdict, shape, evidence, note.
# Evidence is the statute's own words, or a short statement of what is printed.
JUDGED = {
    # parts they looked for under the wrong path, or cited in words with no target
    ("CP", "90.010", "Subsections (d)(2) and (e)-(i)"): (N, "part is printed",
        "(2)(A) the claimant does not serve a report that complies with Section 90.003 or 90.004;",
        "Subsection (d)(2) is printed, run together with its paragraph (A)."),
    ("HS", "85.204", "Subsection (b)"): (N, "part is printed",
        "(b)(1) A health care worker who is infected with HIV", "Subsection (b) is in force."),
    ("WA", "16.053", "Subdivision (1), (3), or (6) of this subsection"): (N, "part is printed",
        "(h)(1) Prior to the preparation of the regional water plan",
        "The words are in Subsection (h)(8), not (g); (h)(1), (3) and (6) exist."),
    ("LG", "43.052", "Subsection (f), a"): (Y, "part not there",
        "The section as printed begins at (f-1); no Subsection (f) follows the heading.", ""),
    ("ED", "12.1054", "Section 12.1054(1)"): (Y, "address omits a level",
        "(a) A member of the governing body of a charter holder ... (1)", "Subdivision (1) is under (a)."),
    ("BC", "121.001", "121.052(7)(B)"): (N, "part is printed",
        "(B) providing parts, such as integrated batteries, to an independent repair provider",
        "Four chapters are numbered 121; they read the age-rating one, the citing text is in the repair one."),
    ("GV", "2054.060", "1.201(39)"): (Y, "part renumbered",
        '(b)(37) "Signed" includes using any symbol; (b)(39) is "Surety"', ""),
    ("EL", "19.004", "85.064(d)"): (N, "part is printed",
        "(d) The authority authorized under Section 85.006 ... [and] (d) Repealed by Acts 2025",
        "Two printings: the citing one and the live (d) both govern elections ordered before the "
        "Secretary of State's report under S.B. 2753."),
    ("EL", "85.068", "85.064(d)"): (N, "part is printed",
        "Text of section prior to repeal by Acts 2025 ... Applies to elections ordered before",
        "The citing section and the cited (d) are repealed together, for the same elections."),
    ("ED", "87.841", "Subdivision (1)"): (N, "part is printed",
        "(1) 1,000 full-time students for one semester if the legislature authorizes revenue bonds",
        "The words and Subdivision (1) are in the same printing of (d); nothing calls (1) expired."),
    # Code of Criminal Procedure chapter 49A, "does not exist in the code"
    **{(c, s, w): (N, "article is printed",
                   "Added by Acts 2025, 89th Leg., R.S., Ch. 202 (H.B. 1610), Sec. 1.01, eff. April 1, 2027.",
                   "Printed now, in force 2027; the citing amendment takes effect the same day.")
       for c, s, w in [("GV", "501.055", "49A.202"), ("HS", "193.0025", "49A.101"), ("HS", "193.0025", "49A.102"),
                       ("PE", "38.19", "49A.151"), ("PE", "38.19", "49A.152"), ("PE", "39.05", "49A.153")]},
    # definitions said to be missing from the section pointed at
    ("CP", "103.002", "501.091"): (Y, "no such definition",
        '501.091 defines only "Correctional facility" and "Offender"; 501.101(a) defines "wrongfully imprisoned person"',
        ""),
    ("ED", "21.04891", "29.052"): (Y, "no such definition", '29.052(1) "Emergent bilingual student" means', ""),
    ("GV", "92.001", "509.001"): (Y, "no such definition",
        '509.001 defines "Digital service" and others, not "Data broker"; 510.001(4) defines it', ""),
    ("GV", "442.0084", "443.015"): (Y, "no such definition",
        '443.015 is "PARKING METERS"; 443.0152(b): "monument" means a marker, memorial, statue', ""),
    ("GV", "443.0081", "443.015"): (Y, "no such definition",
        '443.015 is "PARKING METERS"; 443.0152(b): "monument" means a marker, memorial, statue', ""),
    ("HS", "248.002", "142.001"): (Y, "no such definition", 'No "palliative care" in 142.001.', ""),
    ("LG", "247.001", "212.001"): (Y, "no such definition",
        '212.001 defines only "Extraterritorial jurisdiction" and "Plat"', ""),
    ("OC", "1102.001", "1101.002"): (Y, "no such definition", '1101.002(7) "Sales agent" means', ""),
    ("PE", "32.56", "100B.001"): (N, "definition is printed",
        '(2) "Artificially generated media" means an image, an audio file, a video file',
        "The second Section 100B.001 (cp.100b.v2.htm) defines it."),
    # agencies, acts and rules under old names
    ("FA", "153.502", "United States Immigration and Naturalization Service"): (U, "old name", "", AGENCY),
    ("ED", "51.909", "Immigration and Naturalization Service"): (U, "old name", "", AGENCY),
    ("GV", "493.015", "Immigration and Naturalization Service"): (U, "old name", "", AGENCY),
    ("CR", "62.053", "supervision of the Texas Youth Commission"): (U, "old name", "", AGENCY),
    ("ED", "51.911", "Coordinating Board, Texas College and University System"): (U, "old name", "", AGENCY),
    ("GV", "2256.002", "rules of the National Association of Securities Dealers"): (U, "old name", "", AGENCY),
    ("GV", "493.009", "Texas Commission on Alcohol and Drug"): (U, "old name", "", AGENCY),
    ("IN", "423.103", "Federal Housing Finance Board"): (U, "old name", "", AGENCY),
    ("FA", "231.305", "Texas Department of Human Services"): (Y, "old name",
        'Government Code 2001.223 calls it "the former Texas Department of Human Services"', ""),
    ("GV", "493.013", "Texas Department of Human Services"): (Y, "old name",
        'Government Code 2001.223 calls it "the former Texas Department of Human Services"', ""),
    ("IN", "443.056", "The Texas Workers' Compensation Commission shall"): (Y, "old name",
        "Labor Code 401.025(a): a reference to the Commission means the division or the commissioner",
        "Stale, but the statute itself says how to read it."),
    ("LG", "303.122", "Texas Non-Profit Corporation Act (Article 1396-1.01"): (Y, "old name",
        'Business Organizations Code 22.501 calls it "the former Texas Non-Profit Corporation Act"', ""),
    # readings of the words
    ("CR", "65.001", "elements that are substantially similar to the elements of an offense described by this subdivision."):
        (U, "self-reference", "", "A common drafting form; whether it misleads is a reading."),
    ("PR", "74.508", "custody by this state under Subdivision (4)"): (U, "mis-aimed", "",
        "Subdivision (4) of this subsection and of Section 72.001(a) are both possible."),
    ("PW", "86.0151", "under Section 503(c)(3), Internal Revenue Code"): (U, "mis-aimed", "",
        "Turns on federal tax law; 501(c)(3) is very likely meant."),
    ("PW", "77.037", "authorized by this subsection"): (Y, "self-reference",
        "Section 77.037 has no subsections.", ""),
    ("PW", "77.072", "described in Subsection (a) of this section"): (Y, "part not there",
        "Section 77.072 has Subdivisions (1) and (2) and no Subsection (a).", ""),
    ("SD", "3823.054", "appointed under Section 11"): (Y, "mis-aimed",
        "(1) a director appointed under Section 11", "No Section 11 in the codified chapter."),
    ("WL", "7833", "under Chapter 2 of this title"): (Y, "mis-aimed",
        "Auxiliary Water Laws has Chapters 1, 3 and 11.", ""),
    ("WL", "7846", "under Chapter 2 of this title"): (Y, "mis-aimed",
        "Auxiliary Water Laws has Chapters 1, 3 and 11.", ""),
    ("WL", "7860", "the provisions of Chapter 2 of this title"): (Y, "mis-aimed",
        "Auxiliary Water Laws has Chapters 1, 3 and 11.", ""),
    ("I1", "5.13-2", "This article governs the regulation of insurance described by Section 2 of this article."):
        (Y, "repealed or expired", "Sec. 2. Repealed by Acts 2007, 80th Leg., R.S., Ch. 730", ""),
    ("CV", "8655", "provisions of Art. 658"): (Y, "mis-aimed", "No Article 658 is printed.", ""),
    ("CV", "8656", "denounced in the preceding Art. 658"): (Y, "mis-aimed",
        "The preceding article is 8655; no Article 658 is printed.", ""),
    ("FA", "6.102", "filed under this subsection by"): (Y, "self-reference",
        "(b) A petition for annulment under this section may be filed by: (1) a next friend", ""),
    ("GV", "404.121", "notes issued under this section"): (Y, "self-reference",
        "Sec. 404.121. DEFINITIONS.", "A definitions section issues nothing."),
    ("GV", "501.093", "parties listed in this subsection"): (Y, "self-reference",
        "(b) An agency of the state not listed in Subsection (a)", "The parties are listed in (a)."),
    ("GV", "820.103", "Subsection (b) applies only to a retiree or annuitant who is receiving a cash balance annuity"):
        (Y, "mis-aimed", "(b)(1) ... deposit into each member's individual account",
         "Read literally, (d) takes members out of (b)(1); (b)(2) is meant."),
    ("GV", "840A.104", "Subsection (b) applies only to a retiree or annuitant"): (Y, "mis-aimed",
        "(b)(1) ... deposit into each member's individual account",
        "Read literally, (d) takes members out of (b)(1); (b)(2) is meant."),
    ("HS", "361.202", "specified in this section"): (Y, "self-reference",
        "may extend any period specified in this section if considered appropriate.",
        "The section specifies no period."),
    ("LG", "394.9027", "provided under this subdivision"): (Y, "self-reference",
        "(3) if a matter that is the subject of a notice provided under this subdivision", "(1) is meant."),
    ("SD", "8265.151", "Section 8264.201"): (Y, "mis-aimed",
        "8265.201(a) The district may issue bonds", "8264.201 is another district's bond section."),
    ("SD", "8344.152", "in accordance with this section"): (Y, "self-reference",
        "including the power to divide in accordance with this section.", "The section has no procedure."),
    ("TX", "11.26", "for the tax year to which this section applies"): (Y, "self-reference",
        "(a-11) This subsection applies only in the tax year immediately following", ""),
    ("TX", "160.001", "In this section:"): (Y, "self-reference",
        "Sec. 160.001. DEFINITIONS. In this section:", "160.021 uses the terms, so 'chapter' is meant."),
}


def parse_id(pid):
    """'/us/tx/code/tbc/s121.001~v4/7/B' -> ('BC', '121.001', ('7', 'B'))."""
    t = pid.split("/")
    return CODES[t[4].split("-")[0]], t[5][1:].split("~")[0].upper(), tuple(t[6:])


def rows_of(path):
    with open(path, newline="", encoding="utf-8") as f:
        return list(csv.DictReader(f))


def quote(parts, path):
    """The printed words at path, or at the nearest level above it that exists."""
    for k in range(len(path), 0, -1):
        if parts.text.get(path[:k]):
            return " / ".join(parts.text[path[:k]])[:160]
    return " / ".join(parts.text.get((), []))[:160]


def judge(row, code, section, index):
    key = (code, section, row["words"])
    if key in JUDGED:
        return JUDGED[key]
    tcode, label, path = parse_id(row["target_id"])
    parts = index[(tcode, label)]
    state = parts.state(path)
    if state is None:
        return N, "part is printed", quote(parts, path), ""
    if state == "repealed or expired":
        return Y, state, quote(parts, path), ""
    under = parts.elsewhere(path)
    if under:
        return Y, "address omits a level", quote(parts, tuple(re.findall(r"\(([^)]*)\)", under))), f"Printed at {under}."
    return Y, "part not there", quote(parts, path), ""


def our_checks(res, code, section, row):
    """Which of this project's result files already report the same reference."""
    tcode, label, path = parse_id(row["target_id"]) if row["target_id"] else ("", "", ())
    part = "".join(f"({x})" for x in path)
    hits = []
    for r in res["dangling-refs"]:
        if (r["code"], r["section"].upper(), r["target_code"], r["target"].upper()) == (code, section, tcode, label):
            hits.append("dangling-refs")
    for r in res["plain-citation-faults"]:
        if (r["code"], r["section"].upper()) == (code, section) and r["target"].upper() in row["words"].upper():
            hits.append("plain-citation-faults")
    for r in res["internal-ref-faults"]:
        if (r["code"], r["section"].upper()) == (code, section) and r["cited_part"] in row["words"]:
            hits.append("internal-ref-faults")
    for r in res["subsection-faults"]:
        if (r["code"], r["section"].upper(), r["target_code"], r["target"].upper(), r["cited_part"]) == (
                code, section, tcode, label, part):
            hits.append("subsection-faults")
    for r in res["link-word-mismatch"]:
        if (r["code"], r["section"].upper()) == (code, section) and label and label in r.values():
            hits.append("link-word-mismatch")
    return " ".join(sorted(set(hits)))


def main(root, data_root):
    source = root / "data" / "raw" / "lexifina" / "tx-faults.csv"
    if not source.exists():
        source = data_root / "data" / "raw" / "lexifina" / "tx-faults.csv"
    digest = hashlib.sha256(source.read_bytes()).hexdigest()
    if digest != SHA256:
        print(f"warning: {source} is not the snapshot JUDGED was written for; check new rows by hand")
    theirs = [r for r in rows_of(source) if r["family"] == "reference"]

    index = {}
    for code, chapters in generate.load_corpus(data_root, [], []).items():
        for ch in chapters:
            for s in ch.sections:
                index.setdefault((code, s.label.upper()), subsection.Parts()).add(s)

    names = ["dangling-refs", "plain-citation-faults", "internal-ref-faults", "link-word-mismatch",
             "subsection-faults"]
    res = {n: rows_of(root / "results" / f"{n}.csv") for n in names}

    out = []
    for row in theirs:
        code, section, _ = parse_id(row["provision_id"])
        verdict, shape, words, note = judge(row, code, section, index)
        target = ""
        if row["target_id"]:
            tcode, label, path = parse_id(row["target_id"])
            target = f"{tcode} {label}" + "".join(f"({x})" for x in path)
        out.append([row["id"], row["kind"], row["basis"], code, section, row["words"], target, verdict, shape,
                    " ".join(words.split()), note, our_checks(res, code, section, row)])

    with open(root / "results" / "lexifina-crosscheck.csv", "w", newline="") as f:
        w = csv.writer(f)
        w.writerow(["their_id", "their_kind", "their_basis", "code", "section", "their_words", "their_target",
                    "verdict", "shape", "evidence", "note", "our_checks"])
        w.writerows(out)

    def table(title, keys):
        print(f"\n{title}")
        for k, v in sorted(collections.Counter(keys).items()):
            print(f"  {v:5}  {k}")

    table("verdict", [r[7] for r in out])
    table("their kind, verdict", [f"{r[1]} | {r[7]}" for r in out])
    table("verdict, shape", [f"{r[7]} | {r[8]}" for r in out])
    table("confirmed, by which of our files", [r[11] or "none" for r in out if r[7] == Y])
    table("wrong, by which of our files", [r[11] or "none" for r in out if r[7] == N])
    table("confirmed and not in any of our files, by shape", [r[8] for r in out if r[7] == Y and not r[11]])


if __name__ == "__main__":
    root = pathlib.Path(sys.argv[1]).resolve()
    main(root, pathlib.Path(sys.argv[2]).resolve() if len(sys.argv) > 2 else root)
