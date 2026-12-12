# Lexifina's Texas reference faults, checked against the official text

[lexifina/lean-us-law](https://github.com/lexifina/lean-us-law) publishes 752
Texas faults (CC0). This checks the 280 in its `reference` family against our
copy of the official HTML, as read on 2026-12-11. Row by row:
[results/lexifina-crosscheck.csv](../results/lexifina-crosscheck.csv). The other
four families (text, logic, currency, structure) were not checked.

## Verdicts

| Their kind | Confirmed | Wrong | Not decidable |
|---|---:|---:|---:|
| danglingRef | 169 | 32 | 1 |
| refToInactive | 42 | 1 | 8 |
| definitionRefMissing | 8 | 1 | 0 |
| wrongReference | 13 | 2 | 3 |
| **All** | **232** | **36** | **12** |

- **Confirmed is not the same as serious.** 132 of the 232 are addresses that
  leave out a level: the part is there, one step down. 105 of those cite Water
  Code § 7.187 without its "(a)".
- **Wrong** means the text has what they say it lacks. 32 of the 231 rows they
  mark "proved" are wrong. By what is on the page:
  - 7: the part is in the other printing of the section, or in the other section
    with that number (BC 121.052, BC 100B.001, ED 51.957, EL 85.071, EL 85.064,
    GV 426.002)
  - 6: Code of Criminal Procedure articles in chapter 49A, which are printed, to
    take effect April 1, 2027, with the amendments that cite them
  - 3: the part is a fee schedule row (GV 51.318, LG 133.151), which the HTML
    lays out as `<div>`, not as a paragraph
  - 20: the part is printed where they looked, or in the citing section itself
- **Not decidable** is mostly agencies under old names. The statutes do not say
  what became of them.

## What our checker misses

Our committed checks (`dangling-refs`, `plain-citation-faults`,
`internal-ref-faults`, `link-word-mismatch`) report **6** of the 232. The
prototype below reports 197 more. **29** are reported by neither:

| Class | Rows | Example |
|---|---:|---|
| Self-reference that names the wrong unit | 9 | TX 160.001 "In this section:" for terms used in the chapter |
| Definition not in the section pointed at | 8 | GV 92.001 cites BC 509.001 for "data broker" |
| Reference that resolves to the wrong provision | 6 | SD 8265.151 cites 8264.201, another district's |
| Agency or Act under an old name | 4 | IN 443.056 "Texas Workers' Compensation Commission" |
| Other | 2 | ED 12.1054 cites its own "(1)" for (a)(1); I1 5.13-2 rests on a repealed Sec. 2 |

The first four need someone (or a model) to read the sentence, except that
"section X defines term Y" can be checked mechanically.

## Our 19 dangling references

**None of the 19 is in their list.** All 752 rows were searched for the citing
section and the missing target. The two apparent matches by citing section are
both GV 426.001, where their row is an unrelated `duplicateDesignation`.

## Subsection-level check

`tools/subsection_refs.py` looks inside the cited section for the cited part.
It writes [results/subsection-faults.csv](../results/subsection-faults.csv):
263 candidates.

| Of the 263 | Rows |
|---|---:|
| Also in their list | 172 |
| More Water Code § 7.187 citations without "(a)" | 42 |
| Same pattern as a fault of theirs, another part | 11 |
| Faults not in their list (22 targets; a few only leave out "(a)") | 30 |
| Link goes to the wrong code; the words are right | 5 |
| Not a fault (a range, or a historical "amended Section ...") | 3 |

The last four lines were graded by one reading each. Of their 199 confirmed
faults that name a part, the prototype reports 197 and
`internal-ref-faults.csv` the other 2. That figure is not an independent
measure: the prototype was tuned while reading their rows.

Some not in their list: ED 37.007(d) and TX 201.052(b) are cited but repealed;
GV 431.030(b) requires the report "required under Subsection (a)", which is
repealed; IN 2051.002(4) and (5) are cited from three sections and are not there.

## Recommendation

**Add it, as a tested check beside `citations.py`, not yet as a kernel proof.**
It finds real faults that nothing here looks for, and the answer for a part
depends on parsing that the kernel would take on trust: indentation, lists run
into a sentence, and which printing is meant. In order:

1. Read the text that `generate.paragraphs` drops. Fee schedule rows laid out
   as `<div>` are fixed in commit d10d06f, on branch `claude/angry-cori-cb3548`
   (231 rows), not merged here. HTML tables are still dropped (152 tables in 87
   sections, by that session's count). None of the cited sections behind a
   "not there" or confirmed verdict here holds a table or an unread row.
2. Promote the prototype: tests for the parsing cases it handles, and separate
   states for "leaves out a level" and "not there" so the first does not bury
   the second.
3. Later, resolve which printing or which same-numbered section a citation
   means. Both this prototype and section resolution take the lenient or the
   first reading today.

## Reproducing

```bash
curl -fL -o data/raw/lexifina/tx-faults.csv --create-dirs https://raw.githubusercontent.com/lexifina/lean-us-law/main/results/states/tx/faults.csv
```

```bash
python3 -I tools/subsection_refs.py .
```

```bash
python3 -I tools/lexifina_crosscheck.py .
```

The script computes the verdict where a row names a part, and holds the hand
judgments for the rest. It warns if their file is no longer the one judged.
