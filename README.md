![TEXAS LAW IN LEAN](.github/banner.png)

# Texas law in Lean

The Texas Constitution and the thirty codes the state publishes, written as
Lean 4 data, so the Lean kernel can check what the law says about itself.

Same idea as Lexifina's US federal law in Lean and
[lean-canadian-law](https://github.com/richardsondx/lean-canadian-law):
turn every section into structural data, then prove that each cross-reference
points at something that exists, and list the ones that do not. This is
independent work from the Texas Legislature's own files.

Not legal advice. Check the official text.

## What is here

Counts come from `results/counts.json`, written by the generator. The ones
marked * are also recomputed from the Lean data by `#guard` in `TxLaw/Check.lean`.

| | |
|---|---|
| Codes (the Constitution, Vernon's Civil Statutes, and 29 codes and collections) | 31 |
| Chapters * | 4,984 |
| Sections and articles * | 123,382 |
| Lettered or numbered paragraphs inside them * | 477,974 |
| Tagged cross-references | 125,760 |
| ...checked * | 125,739 |
| ...whose link names nothing at all (not checkable) | 21 |

Source: `https://tcss.legis.texas.gov/resources/Zips/<CODE>.htm.zip`, fetched
2026-12-10. The site says the statutes are current through the 89th
Legislature, 2nd Called Session, 2025.

## Results

**Kernel-proved.** Of 125,739 tagged references:

- 95,271 name a section that exists (`TxLaw.section_references_resolve`)
- 30,449 name a chapter that exists (`TxLaw.chapter_references_resolve`)
- 19 name no section and no chapter of the code they point to
  (`TxLaw.dangling_references_name_nothing`, listed in `results/dangling-refs.csv`)

The 19, read against the text:

| References | What they are |
|---|---|
| 5 | Citations to Government Code §§ 531.001, 531.02012, 531.02013 and 531.0204, from the Family, Government, Health and Safety, and Human Resources Codes. Chapter 531 now holds only a handful of sections and these are not among them; the citing sections still name them. |
| 2 | Government Code § 426.001 cites "Section 4A.202(a), Business & Commerce Code", but the link points at the Code of Criminal Procedure. Business & Commerce Code § 4A.202 exists. The words are right and the tag is wrong. |
| 1 | A source note under Local Government Code § 573.002 ("Renumbered from ... Section 423.002"). Not enacted text; the old number is expected to be gone. |
| 11 | Links inside Vernon's Civil Statutes to "Chapter 3", "Chapter 4" and so on. Those files are numbered title.chapter, so a bare chapter number names no file. A limit of the tagging, not of the law. |

So the text has five stale citations and one mis-tagged one. That is a small
number, and part of the reason is that the state's own tool writes the tags: it
mostly tags what it can resolve. See Limits.

**Kernel-proved, positions only.** 243 section labels occur twice in one code
(`duplicates_real` in each `TxLaw/Check/<CODE>.lean`: both places hold the
label, and they are different places). That there are *only* 243 is computed,
not proved. From `results/duplicate-sections.csv`:

- 123 carry a note at the section saying which version each is ("Text of section as amended by ...")
- 52 sit in two different chapters that share a number
- 68 have no note at the section itself. Many of these are two subchapters
  added under the same letter by different bills, with the note on the
  subchapter heading; they need reading one by one.

**Executable checks** (computed by `tools/generate.py`, not proved):

- 19 chapter files share a chapter number with another, in 8 groups. Business &
  Commerce Code has four different Chapter 121s, each enacted by a different
  2025 bill. `results/chapters-sharing-a-number.csv`
- 9 files in the state's zips are left-over copies its own site no longer
  serves (`cr.17 - Copy.htm`, `pe.22_old.htm`, ...). They are skipped.
  `results/leftover-files.csv`
- 21 links name a code but no section. `results/link-defects.csv`
- 30 links carry a date (`&Date=4/9/2026`); the section they name exists.
  `results/dated-links.csv`

## How the checking works

1. **Structure.** `tools/generate.py` reads the HTML and writes one Lean value
   per chapter: its sections in printed order, each with label, heading and
   paragraph count (`TxLaw/Gen/<CODE>.lean`). Which files count as live
   chapters comes from the site's own chapter list.
2. **Reference proofs.** Each reference is stored with the place its target
   should be: chapter number in the target code, section number in that
   chapter. The kernel goes to that place and compares one number. Each code
   has four theorems in `TxLaw/Check/<CODE>.lean`, all proved by
   `decide +kernel`, and `TxLaw/Check.lean` joins them. A dangling reference is
   checked the slow way: the kernel scans every chapter and section of the
   target code.
3. **Meaning.** `TxLaw/Model.lean` proves what a passing check means: a
   reference that passes names a section that is in the corpus
   (`SecRef.resolves`), and one that passes `absent` names nothing
   (`Dangling.nowhere`).

Labels are compared as numbers: a label's key is its upper-cased bytes read as
one big-endian number (`keyOf`). The per-code theorems depend on no axioms.

A negative test was run by hand: moving one Penal Code reference one section
over, and listing § 31.03 as dangling, both made the build fail.

## A first rules block: theft

`TxLaw/Rules/Theft.lean` goes past structure, for one section: how Penal Code
§ 31.03(e)–(f-2) grades a theft. Each subdivision of (e) is its own definition,
named after the subdivision. Proved from them:

- the seven dollar bands leave no gap and do not overlap (`value_alone_gives_one_grade`)
- every theft gets some grade (`some_grade_applies`)
- **the text gives two grades for one set of facts** (`e_gives_two_grades`):
  a firearm worth $50 is a Class C misdemeanor under (e)(1) and a state jail
  felony under (e)(4)(C), and (e) does not say which governs
- **(f) and (f-1) do not say whether their increases add up**
  (`increases_can_differ`): the same facts are a third degree felony on one
  reading and second degree on the other

Where an answer needs a choice (the higher grade governs; one increase, not
two), the choice is named in the definition's comment. These statements should
be read against the statute by someone who knows Texas criminal law before
anything is built on them.

## Rules blocks across the codes

`TxLaw/Rules/<CODE>/<Block>.lean` holds 161 blocks in the theft block's style,
written by a swarm of agents and checked by the build. A task master picked
rule-like provisions from the inventory (dollar bands, deadlines, thresholds,
votes, rates, waiting periods) and grouped them into blocks without overlap.
One worker wrote each block from the downloaded text (`tools/show.py`), and an
independent reviewer read it against the statute. Flagged blocks were
repaired, and overseer rounds rechecked every file and queued new blocks.

| | |
|---|---|
| Blocks passing `tools/check_rules.py` | 161 of 161, in 30 codes and the Houston ordinances |
| Theorems written | 3,877 |
| Worked examples (`#guard` / `example`) | 1,229 |
| Sections cited (`cites`, each checked to exist by `#guard citesExist cites`) | 1,850 |
| Case-law questions | 831: 22 answered by a Texas court (`Ruling`), 809 still open (`Settled` stubs) |
| Lines | 92,230 |

`tools/check_rules.py` compiles each file on its own. It fails a file with
`sorry`, `axiom`, `native_decide`, `unsafe` or Mathlib outside the stub shape,
or with no checked `cites` list. It writes `results/rules.csv` (one row per
block), `results/rules.json`, and `TxLaw/Rules.lean`, which imports every
passing block. `TxLaw.lean` imports that.

**Axiom audit.** Every theorem in `TxLaw.Rules` was checked with
`collectAxioms`: 15,463 in all on 2026-12-11, including Lean's generated
lemmas and the Houston ordinance blocks. 994 depend on `sorryAx`, and all of
them are `CaseLaw.*_settled` stubs. The rest use at most
`propext`, `Quot.sound` and `Classical.choice`.

| Code | Blocks | Theorems | Examples | Case-law questions |
|---|---|---|---|---|
| AG | 4 | 77 | 26 | 12 |
| AL | 4 | 95 | 19 | 22 |
| BC | 5 | 133 | 48 | 31 |
| BO | 4 | 79 | 43 | 18 |
| CN | 3 | 75 | 17 | 17 |
| CP | 8 | 175 | 56 | 33 |
| CR | 7 | 152 | 76 | 35 |
| CV | 1 | 18 | 7 | 5 |
| ED | 4 | 101 | 33 | 23 |
| EL | 6 | 149 | 45 | 29 |
| ES | 5 | 114 | 26 | 30 |
| FA | 6 | 147 | 55 | 37 |
| FI | 5 | 148 | 36 | 28 |
| GV | 8 | 201 | 67 | 42 |
| HR | 3 | 69 | 20 | 11 |
| HS | 7 | 152 | 47 | 22 |
| IN | 5 | 125 | 39 | 30 |
| LA | 6 | 185 | 34 | 45 |
| LG | 4 | 99 | 30 | 20 |
| NR | 4 | 98 | 27 | 22 |
| OC | 4 | 101 | 45 | 24 |
| PE (with `Rules/Theft.lean`) | 10 | 224 | 65 | 44 |
| PR | 7 | 167 | 54 | 41 |
| PW | 4 | 95 | 32 | 22 |
| SD | 14 | 311 | 99 | 61 |
| TN | 6 | 166 | 40 | 35 |
| TX | 8 | 190 | 72 | 43 |
| UT | 4 | 114 | 31 | 24 |
| WA | 4 | 100 | 32 | 19 |
| Houston (`Rules/Houston/Noise.lean`) | 1 | 17 | 8 | 3 |

**Questions only case law can settle.** Where the text leaves a choice, a block
picks one reading to compute with, and records the question in a
`namespace CaseLaw` block:

```lean
def whichGradeGoverns : OpenQuestion where
  sections := [(.PE, "31.03")]
  question := "..."
  assumed  := "The highest grade the text gives (`grade`)."
theorem whichGradeGoverns_settled : Settled whichGradeGoverns := sorry
```

Where a Texas court has answered one, the stub is replaced by a
`def whichGradeGoverns_ruling : Ruling whichGradeGoverns` naming the opinion,
the court, and the court's words, and the definitions follow the court. 22
questions are answered so far, 9 by the Supreme Court of Texas or the Court
of Criminal Appeals. Three of the answers rewrote a block. For example, the
theft block now lets the State charge any grade the facts meet (*Earls v.
State*, Tex. Crim. App. 1986). `tools/check_rulings.py` checks each quote word
for word against the opinion. See `docs/CASELAW.md`.

`OpenQuestion`, the opaque `Settled` and `Ruling` are in `TxLaw/Rules/Core.lean`. This
`sorry` is the only one `check_rules.py` accepts. Each one marks a reading that
a court, not the kernel, has to confirm. Each block was written by a model, not
a lawyer. Its theorems are proved about the reading it states, so read the
block against the statute before relying on it.

### Coverage: how much of the text the blocks reach

`tools/coverage.py` counts a section as covered when a passing block names it
in `cites`, and weighs each section by its lines of official text (the section
line plus one per lettered or numbered paragraph, from
`data/derived/text/<CODE>.jsonl`). Cited is not modelled: a block may cite a
whole section and encode one subsection of it, or cite a definition it only
uses. So these are upper bounds on what is encoded.

| | Covered | Of | |
|---|---|---|---|
| Sections | 1,852 | 123,382 | 1.50% |
| Lines of text | 19,530 | 661,542 | 2.95% |

The Penal Code is furthest along (41.7% of its lines); the Special District
Local Laws Code, the largest, is at 0.7%. Per-code figures are in
`results/coverage.csv`.

```sh
python3 -I tools/coverage.py .                    # table; writes results/coverage.csv and .json
python3 -I tools/coverage.py . --by-chapter PE    # which chapters of one code are reached
python3 -I tools/coverage.py . --fail-under 2.5   # exit 1 if line coverage drops below 2.5%
```

## Checking a case against the rules

A case in `cases/<slug>/` is the facts in words (`case.md`) and the same facts
as values of the rules blocks' types (`Case.lean`). Two commands from
`TxLaw/Cases/Harness.lean` do the checking:

- `#rules facts shown` runs every definition of the block that defines the
  type of `facts` that the given values can fill, and prints what each says
  about this case. A rule whose last argument is an enumeration (`applies f g`)
  is run for each value, so a case where the text gives two grades shows up.
  The block's open questions are listed with the answers its results assume.
- `#claim "Charged as a third degree felony" : Theft.punishedAs facts shown = .third`
  is proved by the kernel (`decide`) if it holds, and reported with what the
  rules give instead if it does not.
- `#rejected "Court of appeals (reversed): ..." : p` is a result the court
  rejected; the rules agree with the court when `p` is false.

```sh
lake build TxLaw.Rules TxLaw.Rules.Theft TxLaw.Cases.Harness
python3 -I tools/case.py catalog                 # results/rules-catalog.jsonl: every block's fact types and rules
python3 -I tools/case.py find catalytic converter firearm   # which blocks a case touches
python3 -I tools/case.py show Theft              # a block's fields, with their docstrings
python3 -I tools/case.py new my-case             # cases/my-case/case.md and Case.lean
python3 -I tools/case.py check my-case           # cases/my-case/report.md; exit 1 if a claim fails
```

Turning words into field values is the step a program cannot check. In Claude
Code the project skill `.claude/skills/case` does it: it reads the facts,
picks blocks from the catalog, writes `Case.lean`, runs the check, and records
every judgment it made in `case.md`. Everything proved is proved about the
facts as formalized, under the readings each block names.

`cases/catalytic-converter` is a made-up example across three blocks
(theft grade, criminal limitations, Theft Liability Act). Its report finds that
a $4,300 judgment exceeds what § 134.005(a)(1) allows ($1,800 actual plus at
most $1,000 additional), that (e)(2)(B) and (e)(4)(G) give two grades, and
that the punishment is third degree with one increase and second with two.

### Real cases as tests

Decided cases are test cases for the blocks: the facts are inputs, the court's
result is the expected output, and a block that gives something else is either
misreading the statute or reading an open question differently from the court.
`tools/select_cases.py` picks candidates from the CourtListener Texas slice (see
`docs/CASELAW.md`): opinions of the Supreme Court of Texas and the Court of
Criminal Appeals that cite a block's primary sections, ranked by how often later
opinions cite them and by date. Each one judged testable becomes a case in
`cases/<court>-<year>-<name>/`; the rest are listed with the reason in
`cases/triage/`. `python3 -I tools/case.py index` writes `cases/INDEX.md`.

### Time

The blocks read the statutes as they stand now; a case is governed by the text
in force on some earlier date (for an offense, the day it was committed). Three
pieces handle that:

- **`#date`** in a case names the governing date. `results/section-amendments.csv`
  (188,862 acts, from every section's source note, with effective dates) gives
  the amendments to a block's sections after it.
- **Dated rules** take a `Day` and pick the version in force on it.
  `TxLaw/Rules/Theft.lean` § 4 has six versions of § 31.03(e)–(f-2) from
  1 September 2011, read from the enrolled bills; `appliesIn_current` proves the
  latest is the text the rest of the file reads, and `hb1396_changes_the_grade`
  that $600 taken on 31 August 2015 is a Class A misdemeanor and on
  1 September a Class B. A block's `versioned` list names the sections its dated
  rules account for.
- **Stale claims.** A claim that reads only today's text, in a block whose
  primary sections were amended after the governing date, is reported as stale
  rather than as passing or failing. `cases/INDEX.md` totals the amendments
  behind stale claims by block: the list of dated rules worth writing next.

## The City of Houston: Charter and Code of Ordinances

`TxLaw/Houston/` holds the Houston City Charter and all 47 chapters of the
Code of Ordinances as Lean data, checked the same way as the state codes.
Counts come from `results/houston/counts.json`.

| | |
|---|---|
| Charter articles / sections | 15 / 162 |
| Code chapters | 47 |
| Code sections (including 490 "Secs. … Reserved." ranges) | 5,027 |
| Articles / divisions | 319 / 358 |
| Lettered or numbered paragraphs | 8,177 |

**Source.** The publication PDF that Municode's Houston library offers through
"Download Publication PDF" (2,701 pages, created 2026-12-08). It is the printed
looseleaf edition through **Supplement No. 92 (Ord. No. 2026-0650, July 22,
2026)**. The website was at Supp. 93 Update 5 (Ord. No. 2026-1018) on the
same day, so the last few months of ordinances are not here. Municode marks
the PDF "not an official copy".

**Kernel-proved** (`TxLaw/Houston/Check.lean`, all by `decide +kernel`, no
axioms). The citations are found in plain words, since the print has no links:

- 2,920 citations of a Code section name a section that exists, at the place recorded (`local_refs_resolve`)
- 473 citations of a Code chapter name a chapter that exists (`local_chapter_refs_resolve`)
- 74 citations of the Charter ("Art. II, § 16") name a Charter section (`charter_refs_resolve`)
- 295 citations of a Texas code section and 243 of a Texas code chapter
  resolve against the state corpus above (`state_refs_resolve`, `state_chapter_refs_resolve`)
- 186 Code section citations, 2 Charter citations and 19 state-code citations
  name nothing (`*_dangling_name_nothing`, listed in `results/houston/dangling.csv`)
- In 597 articles and divisions, every section is numbered inside the range the
  chapter's outline gives it (`parts_in_range`). 173 sections are not
  (`out_of_range_real`, `results/houston/out-of-range.csv`)
- 6 labels are printed twice (`duplicates_real`)

What the dangling and out-of-range lists hold, read against the print:

| | |
|---|---|
| 66 | Code citations whose number falls in a "Reserved" range: they cite sections since repealed |
| 47 | Editorial "Cross reference" notes in 26 places citing §§ 16-76 and 16-78 (fines against corporations, payment of fines): Chapter 16 no longer has them |
| 73 | Other Code citations to sections that are not there (e.g. § 7-7 from six sections of Chapter 7; §§ 49-27, 49-271 from Chapter 47 when there is no Chapter 49). Some are FDA Food Code numbers the pattern did not tell apart |
| 19 | State-code citations, among them: § 34-38 says sexual assault is defined in "§§ 21.011 and 21.021 of the Texas Penal Code" (it is §§ 22.011 and 22.021); "§ 2.12" and "Chapter 45" of the Code of Criminal Procedure, both moved when that code was recodified in 2025; Government Code §§ 534.152 and 431.005, which the state corpus does not have |
| 2 | Charter citations to "Art. XI, § 9" (the Charter ends at Article IX) and "Art. II, § 16j" |
| 173 | Sections outside their outline range. Mostly stale outlines: Chapter 23 (Lake Houston) was renumbered and its outline was not, Chapter 11 Art. III is outlined as §§ 11-32—11-56 but runs to 11-77, Chapter 17's outline gives each article a range that its body has since outgrown |
| 6 | A section and a "Reserved" range that start at the same number, e.g. "Sec. 47-826. Record review." then "Secs. 47-826—47-840. Reserved." |

`results/houston/anomalies.csv` lists misprints the parser repaired so it
could read on: three outline ranges ("§§ 9-351—9-9-400", "§§ 45-451—45-45-460",
"§§ 2-501—520"), three headings ("Sec.10-176.", "Secs. 14-218, 219.", and
"Secs. 28-159—25-160." printed in Chapter 25), one heading cut off at the foot
of a page ("Secs. 34-63—34"), and labels printed out of order. The Charter's
table of contents and its body agree, section for section.

**How it is read.** `tools/houston_text.py` rebuilds reading order from word
positions (`pdftotext -tsv`): the print has two columns, and plain extraction
reads across them. `tools/houston.py` then finds headings by their shape,
skips the section listings that open chapters and articles, counts paragraphs,
and finds citations by pattern. A dash-numbered citation followed by "of the …
Code" naming another document is skipped (11 of them). The ranks that order
sections (`28-81` → 81000, `10-301.1` → 301001) are described in
`TxLaw/Houston/Model.lean`.

**Definitions** (`tools/houston_defs.py` → `TxLaw/Houston/Defs.lean`,
checked in `TxLaw/Houston/DefsCheck.lean`). Every section headed "Definitions"
(236; 234 parse, two are prose) is split into entries: `Term means ...`, as well
as `Term. ...` and `the term "x" shall mean`. That gives 2,810 entries for 2,011
terms (`results/houston/definitions.csv`). A term's key is its letters, so
"multi-family" and "multifamily" are one term; a definition's wording key is its
letters and digits. The kernel proves that every entry is in the section it
names (`defs_placed`), and that the 281 terms defined more than once are exactly
the runs of equal keys in the sorted data (`repeated_exact`). It also proves
that 266 of them are defined in different words and 15 in the same words
(`differing_exact`, `same_words_exact`). A negative test (an entry moved one
section, or one term dropped from `differing`) fails as it should.
The pairs, with a fuzzier comparison, are in `definition-clashes.csv`. Nearly all of these are scoped to their own chapter
or article, so they vary without contradicting each other. What does disagree:

- **§ 46-16 has the noise gap's twin.** A daytime trip starts 6:00 a.m. to
  8:00 p.m. and a nighttime trip 8:01 p.m. to 5:59 a.m. § 46-31(a) caps the
  metered fare only for those two, so a cab trip that starts in the 59 seconds
  after 8:00 p.m. or after 5:59 a.m. has no cap. (Same open reading as § 30-1.)
- **The central business district.** Seven sections define it by the same
  metes and bounds. § 39-1 (solid waste) runs "northeasterly" from
  US 59 / I-45 where §§ 26-2, 40-351, 40-361, 40-451, 42-1 and 46-1 run
  "northwesterly", and that is the only difference (`cbd_39_1_differs`,
  stated on the wording keys).
- **Article XVI of Chapter 2.** § 2-522 sits in Division 2 but defines
  "director" "as used in this article", with the director's designee. That
  reaches § 2-507 in Division 1, which defines director without the designee.
- **§ 45-361 vs § 1-2.** § 1-2 defines a major collector street for the whole
  Code by its designation on the major thoroughfare and freeway plan. § 45-361
  defines it by function (it collects traffic from local and minor collector
  streets).
- **"Minor"** is under 18 in §§ 5-46, 7-1 and 36-71, and under 17 in §§ 10-541,
  28-17 and 28-171 (curfew). These are scoped and likely intended.

94 definitions are pointers ("has the meaning ascribed in section X"). Four point
into the FDA Food Code. Of the 90 that name a Code section, every target
exists (`pointers_placed`), 58 resolve to an entry of that section defining the
term (`pointers_resolve`), and 32 do not (`pointers_miss`). In 11 of the 32 the
term does not occur in section X's text at all (a `#guard`: substring search
over whole sections is too slow for the kernel):

- § 15-16 "discriminate" (§ 17-2);
- § 21-167 "child care facility" and "nursing home" (§ 28-222);
- § 25-101 "civilian traffic controllers" (§ 25-51) and "downtown area" (§ 42-1);
- "food", "food service establishment", "packaged" and "service animal",
  pointed at § 20-18 from §§ 32-222, 40-261, 46-1 and 47-411. § 20-18 now
  defines only "department", "extensively remodeled" and "frozen dessert",
  since Chapter 20 adopted the FDA Food Code.

In the other 21, section X mentions the term without a definitions entry for
it. Some of those are defined in running text (§ 28-17's "minor is a human being
under the age of 17 years"). Others are only used there, which needs reading:
§ 42-1 "sidewalk" (§ 40-551; the definition is in § 40-552), § 45-2 "meter"
(§ 26-181), § 46-1 "disability" (§ 17-2), § 21-167 "hospital" (§ 28-222).

**A rules block: noise (Chapter 30).** `TxLaw/Rules/Houston/Noise.lean` writes
out the measurable rules: the § 30-1 day and night hours, the § 30-5 decibel
limits, the § 30-8(b) and § 30-9(a)(4) commercial-establishment permit windows,
the § 30-16 defenses that turn on time and level, and the § 30-17 offense
count. Proved from them:

- **Day and night do not meet** (`neither_day_nor_night`). Daytime ends at
  10 p.m. and nighttime begins at 10:01 p.m.; nighttime ends at 7:59 a.m. and
  daytime begins at 8 a.m. Whole minutes are all covered, but 118 seconds a day
  are neither, and in them § 30-5 sets no residential limit
  (`residential_limit_lapses`). § 30-2's general prohibition still applies.
- **The commercial permit's late window inherits the gap**
  (`late_window_has_no_limit_at_first`), and at 10 p.m. exactly the permit
  gives two limits, 75 and 65 dB(A) (`ten_pm_two_limits`).
- **"After 10 p.m." in § 30-8(b) has no end.** Read as the rest of the calendar
  day, an establishment without a permit may play to 58 dB(A) at 3 a.m.
  Saturday, while one with a permit may not be heard past its property line
  (`permit_can_be_stricter_than_none`). Read as running into the morning, the
  gap closes (`overnight_reading_closes_it`).
- **"Each hour or portion thereof"** (§ 30-17) counts twenty minutes across the
  hour as one offense or two, a $2,000 or $4,000 ceiling (`hour_or_portion_can_differ`).

The three open readings are recorded as case-law questions, as in the theft block.

## Limits

- Only *tagged* references are checked. A citation printed as plain words with
  no link is not seen.
- A link names a section or a chapter, never a subsection. "Section 4A.202(a)"
  is checked as far as § 4A.202.
- The text of each section is not in the Lean data, only its label, heading and
  paragraph count.
- A reference is resolved against the first section carrying its label. Where a
  label occurs twice, the check does not say which one was meant.
- The Texas Administrative Code is not here. Session laws are raw files only:
  `tools/fetch_session_laws.py` fetched 12,981 of the 12,985 enrolled bills
  that source notes link to (`data/raw/session-laws/`, 662 MB, from the
  Legislature's FTP site). Three are not on the FTP site, and one link name
  does not parse (`manifest.csv`). Court rules are split by
  `tools/court_rules.py`. 691,439 Texas opinions from CourtListener cite 20,643 current sections
  952,360 times (`results/caselaw-statute-citations.csv`). Only 22 of the
  rules blocks' open questions have a court's answer recorded; see
  `docs/CASELAW.md`.

## Reproduce

```sh
tools/fetch.sh                      # 31 zips and chapter lists, about 42 MB
python3 -I tools/generate.py .      # writes TxLaw/Gen, TxLaw/Check, results/
lake build                          # about a minute on a 16-core Mac
```

Houston: open the code at `https://library.municode.com/tx/houston/codes/code_of_ordinances`
in a browser, use "Download Publication PDF", and save it as
`data/raw/houston/code_of_ordinances.pdf`. The download link Municode issues
expires after an hour, and the site does not serve scripts, so this step is by
hand. Then (needs poppler's `pdftotext`):

```sh
mkdir -p data/derived/houston
pdftotext -tsv data/raw/houston/code_of_ordinances.pdf data/derived/houston/words.tsv
python3 -I tools/houston_text.py .
python3 -I tools/houston.py .       # after the state corpus: it reads TxLaw/Gen
python3 -I tools/houston_defs.py .  # definitions: TxLaw/Houston/Defs*.lean, results/houston/definition*
lake build                          # the Houston checks add about two minutes
```

Lean 4.36.0 (`lean-toolchain`). No dependencies.

## Harris County Code

The county's own regulations, as Harris County publishes them at
`https://harriscounty.municipalcodeonline.com/book?type=ordinances`: orders,
rules and regulations of Commissioners Court arranged into numbered chapters.
The site's notice says the arrangement is for convenience only, and that the
Court's orders as kept by the County Clerk govern. Fetched 2026-12-10.

| | |
|---|---|
| Chapters with text (26 of the 50 are "Reserved For Future Expansion") | 24 |
| Provisions (every heading the site prints) | 2,560 |
| Paragraphs and list items | 15,332 |
| Links to a section of a Texas code / to a chapter | 542 / 300 |
| Links from one county provision to another | 495 |

Counts are in `results/harris/counts.json`. Per chapter: `results/harris/chapters.csv`.

The chapters do not share a numbering scheme (`Sec 1.01`, `Sec 7`, `II A`,
`5.1`, headings only), so a chapter is a list of provisions identified by the
site's anchor name (`Sec_1.01_Authority`), the thing its internal links point
at (`TxLaw/Harris/Model.lean`, data in `TxLaw/Harris/Gen/`).

**Kernel-proved** (`TxLaw/Harris/Check.lean`, `decide +kernel`, no axioms):

- the 542 section links and 300 chapter links into the state codes name a section
  or chapter that exists, at the place in `TxLaw.corpus` that the link records
- 9 state links name no section and no chapter of their code (`results/harris/dangling-state-refs.csv`):
  - Code of Criminal Procedure Art. 2.12 (three provisions in chapters 28 and 32) and Art. 45.051 (chapter 5 § 15, twice).
    Both were recodified in 2025, into chapters 2A and 45A.
  - Health and Safety Code § 769.003, cited for the penalty in the three boarding home provisions of chapter 28. Chapter 769 has no § 769.003.
  - "Government Code, Section 2257.2" (chapter 16 § 5.10). There is no such section.
- the 495 internal links name a provision at the place the link records
- 41 internal links name an anchor the code does not have (`results/harris/dangling-internal-refs.csv`).
  The site cannot follow them. Most are spelling slips (`Section_8_…` for `Sec_8_…`);
  `results/harris/dangling-internal-by-label.csv` says what each one's number names.
  11 point at material the online code does not carry, or carries under another name:
  Subchapter 42C, appendices to chapter 36, Articles II and V of the chapter 16
  investment policy, Subchapter 41D, Fire Code chapter 4.

48 more links are not links at all: `{Cross Reference Chapter 1, Section 2 …}`
text in the href, or a pasted statute (`results/harris/link-defects.csv`).

### Coverage: nothing left out

`TxLaw/Harris/Coverage.lean` is a ledger with one entry for each of the 2,560
provisions. Each entry has exactly one status:

| Status | Meaning | Count |
|---|---|---|
| `encoded` | a rules block cites it in `countyCites` and models what it says | 2,088 |
| `heading` | it has no text of its own (a chapter, subchapter or article title) | 321 |
| `narrative` | its text states no rule: a purpose statement, recitals, findings of fact, a severability clause, a history note, a title page; the note says which | 117 |
| `external` | its whole content is a document the data does not hold: a linked figure or drawing, a code adopted by reference (the 1987 and 1993 Houston sign codes, the FEMA flood study, 25 TAC ch. 228); the note names it | 34 |
| `uncovered` | none of the above | **0** |

Kernel theorems:

- `ledger_lists_every_provision`: the ledger names every provision of the code, in order, and nothing else.
- `nothing_uncovered`: no entry is `uncovered`.
- `every_judgement_has_a_note`: every `narrative` and `external` entry says why.

The ledger is generated by `tools/harris_coverage.py`. It reads each block's
`countyCites` and the hand-written judgements in `data/harris/coverage/CNN.csv`,
and writes `results/harris/coverage.csv`. A new provision in the download, or a
citation dropped from a block, makes the build fail until it is accounted for.

When the text points to a value without stating it, the value is a named
parameter, and the theorems hold for every value. Examples are the Fire Code's
permit fees "set by Commissioners Court", its hydrant spacing (IFC Appendix C),
the tax sale's "$TBD" registration fee, and the OSSF soil table that arrives
empty.

### Every provision formalized: the norm layer

The rules blocks model regulations each in its own style. The norm layer gives
every rule-bearing provision one uniform, typed form. Each operative clause
becomes a `Norm` (`TxLaw/Harris/Norm.lean`) with these fields:

- a **kind**, one of 31 categories
- **who** is bound and toward **whom**, as typed parties (joint, alternative and "each of" actors included)
- the **act**
- **conditions** and **exceptions**, as structured terms
- **values**: money in cents, exact decimals with units, dates, rates, and named parameters for amounts set elsewhere
- **timing** (clock windows that wrap past midnight, windows with both ends, "during tenure or one year after"), **sanctions** (including administrative ones and discretionary "may" sanctions), and **references**, both to county provisions and to state sections
- a **table**, where the text has one
- **model**: the rules-block definitions that encode the clause, as names Lean checks exist
- **issues**: ambiguities, conflicts, gaps, typos, dangling references and stale references, each with a gloss

`TxLaw/Harris/Norms/` holds 56 shard files with 14,760 norms in about 67,700 lines.

| Kind | Norms | Kind | Norms | Kind | Norms |
|---|---|---|---|---|---|
| obligation | 3,184 | standard | 2,808 | definition | 1,298 |
| power | 956 | prohibition | 802 | procedure | 748 |
| construction | 727 | permission | 605 | exemption | 453 |
| deadline | 450 | recommendation | 422 | record | 326 |
| scope | 294 | penalty | 292 | eligibility | 290 |
| fee | 221 | composition | 202 | purpose | 197 |
| adoption | 75 | establishment | 60 | effective | 59 |
| amendment | 57 | ground | 44 | validity | 40 |
| liability | 34 | undertaking | 30 | severability | 27 |
| contractTerm | 26 | localAmendment | 23 | designation | 6 |
| target | 4 |  |  |  |  |

**Checked by Lean.** Each shard ends with `#guard shard.problems.isEmpty`, and
`TxLaw/Harris/Norms.lean` adds the global checks.

- Every non-blank line of every provision in a shard is covered by one of three things:
  - a norm
  - a `SameAs` link to word-for-word identical text elsewhere (131 such links)
  - an aside: a history tag, editor's note, caption, placeholder, example, recital, attestation or bibliography line (2,498 asides)
- Every source exists, and every line number is in range.
- Every county cross-reference and every state citation resolves.
- Each kind carries the fields it needs, and every quantity is well formed.
- Together the shards take in every provision the ledger marks `encoded` (`unformalized` is empty).
- **Whole-code line coverage.** Every non-blank line of all 2,560 provisions is covered by some shard, whatever the provision's ledger status (`uncoveredAnywhere` is empty). That includes purpose statements, recitals and adoptions by reference; shard S44 holds the narrative and external provisions not already covered elsewhere. Removing S44 makes the check fail on exactly its 114 provisions.
- Norm ids are unique across the whole code.

**Deduplication.** `tools/harris_dedup.py` finds 453 clusters of identical or
near-identical provisions and paragraphs. It normalizes whitespace, case and
history tags, and scores similarity with token-shingle Jaccard; the parameters
are in `data/harris/norms/dups.json`. An identical copy is linked with `SameAs`,
not formalized twice. A near-copy that differs is formalized in full and
carries a `differs` issue saying how; there are 563 of these.

**Issues recorded on the norms (4,153):**

| ambiguous | gap | differs | typo | conflict | dangling | stale |
|---|---|---|---|---|---|---|
| 1,354 | 1,117 | 572 | 532 | 345 | 164 | 69 |

**How it was made.**
1. A taskmaster agent designed the schema and the dedup, split the code into 43 shards, and formalized the first one itself.
2. Then 42 workers formalized the remaining shards.
3. Then 42 verifiers re-checked every provision of each shard against the text. They fixed 449 errors in place and added 40 clauses the workers had missed.
4. A second run extended the schema, adding constructors and never removing any, for the places where the first run could only approximate the text. Revisers then rewrote 1,636 norms across 55 shards, added 148, and wrote S44. A verifier checked each shard again.

About 236 approximations remain, each recorded on its norm. Most are faithful to the text as written: a timing of "as soon as practicable", or a passive "shall be revoked" that names no actor.

The tools for this are `tools/harris_shards.py` (`build`, `show <id>`, `lean <id>`, `prov <chap> <anchor>`, `lines`) and `data/harris/norms/BRIEF.md`.

Lean checks the structure and the coverage, not the reading. A norm can still
misstate its clause, so the same caveat as for the rules blocks applies.

### Rules blocks

`TxLaw/Harris/Rules/`: 120 blocks covering every chapter. Each is written
from the downloaded text in the style of the theft block. Each cites the
provisions it encodes by anchor and checks with
`#guard countyCitesExist countyCites` that they exist. In all there are 2,649
theorems and 786 worked examples, in about 73,000 lines. Each block's doc
comment lists the readings it had to choose between. The first eleven are
tabled below; findings from the rest follow.

| Block | Chapter | What the text gets wrong or leaves open (each a theorem) |
|---|---|---|
| `Floodplain` | 19 | § 5.01 deems a structure substantially damaged when an insurance payment exceeds 95 % of its value, then says a house with its floor at or above the 100-year level "cannot be" substantially damaged (`sec501_conflict`). Ground exactly at the base flood elevation fits neither permit class (`no_class_at_the_bfe`). § 4.04 cites § 2.43 for the definition in § 2.45. |
| `GameRooms` | 28 | The 2- and 5-year look-back in 2.2(b)(1) does nothing, because 3.8 bars the same convictions with no time limit (`lookback_is_ineffective`). Six machines held by two owners is a game room or not, depending on whether they are counted together (`six_machine_readings_differ`). 2.3 cites § 2001.174 of the "Local Government Code"; the section is in the Government Code. |
| `Towing` | 28 | Article X is printed twice, and the copies disagree: the storage lot "shall" or "may" try to phone the owner (`phone_attempt_conflict`). D cites "subsection (B)" for a list that is in (C). |
| `PoolSpa` | 43 | The permit is per pool, but the fee is per filter system (`permit_count_and_fee_measure_differently`). A repeat offense carries up to $1,000 and 30 days in jail, beyond a Class C misdemeanor (`enhanced_exceeds_class_C`). There is no fee for a fourth re-inspection. |
| `FoodEstablishments` | 20 | A bar that only cuts citrus garnishes is both Category A ($365) and Category B ($165) (`garnish_fits_A_and_B`). A shop selling only prepackaged food fits no category (`packaged_snacks_fit_no_category`). |
| `Animals` | 5 | Read literally, 4.11 sets no fee for a licensed, unneutered animal impounded the first time (`s4_11_literal_gap`). 4.12 and 5.3/5.5 give two fees for one animal (`s4_12_overlap`, `s5_3_and_5_5_overlap`). 8.3 cites "8.1(b)", which does not exist. |
| `FireCode` | 38 | A fireworks structure up for exactly 180 days is neither temporary (§ 5609.2.1, "less than") nor permanent (§ 5609.2.2, "more than"), though § 202 calls it temporary (`day_180_gap`). § 322.4.3.6 says "20 feet (4572mm)"; 4572 mm is 15 ft (`battery_mm_conversions`). A gate can pass § 503.6.1 and fail § 506.1.3.3 (`gate_rules_differ`). The Introduction adopts the 2021 IFC; Appendix B and the exhibits refer to 2018. |
| `Alarms` | 9 | A holder who asks for a hearing and loses can never be reinstated at the same site, because § 16a allows reinstatement only when no hearing was requested (`hearing_forecloses_restoration`). § 14a says "may be revoked" where §§ 5c and 11b say "shall" (`repair_ground_may_and_shall`). A permit ending "the last day of the twelfth month" is exactly 12 months only if issued on the 1st (`twelfth_month_readings`). |
| `Infrastructure` | 42A | § 6.02 sets a minimum roadside ditch grade of 0.1 ft per 100 ft; § 7.05 sets 1.0 % (`ditch_grade_conflict`). § 7.03 says how to build cold joints; § 7.05 prohibits them (`cold_joint_conflict`). §§ 11.01 and 11.02 give opposite liability for latent defects (`latent_defect_conflict`). § 6.03 introduces an orifice equation and prints none. |
| `OnSiteSewage` | 42 | § 285.3 requires notice "at least five working days" before an inspection, and the next sentence "at least 24 hours" (`inspection_notice_conflict`). All 153 cells of Table VIII follow one formula rounded to the foot, so some give less area than the formula requires (`tableVIII_rounds_short`), and many exceed the 150 ft limit on one excavation (`tableVIII_over_150`). § 285.7 cites "§185.591(14)". |
| `TaxAbatement` | 44 | Nothing caps the stacked incentive rate, which can pass 50 % (`incentives_can_pass_fifty`). § 10 says the guidelines were in effect only until April 24, 2025, yet the code still carries them (`sunset`). |

More findings, each a theorem in the block named:

- **Boards (ch 3)**
  - The Flood Resilience Task Force's quorum example (9 of 17) contradicts its own "50 % plus one" formula, which needs 10 (`BoardsFloodTaskForce.example_quorum_vs_formula`).
  - The Land Trust's certificate lets one board dissolve it by majority; its bylaws need both boards unanimous (`BoardsLandTrust.dissolution_conflict`).
  - The Industrial Development Corporation's bylaws can be amended without the county approval LG § 501.064 requires (`BoardsIndustrialDev.bylaw_amendment_omits_county_approval`).
- **Investments (ch 16)**
  - The Atlas 14 worked example applies 0.20 ac-ft/ac to 1984–2004 roads where its own table says 0.15. That overstates the result by $713,250 ($19,242,000 against $18,528,750) (`InvestmentMobilityAtlas14.illustration_overstates`).
  - §§ 5.06 and 5.07 set different weighted-average-maturity rules (`InvestmentPolicy.wam_rules_differ`).
- **Procurement (ch 15):** a debriefing held on time can come after the protest deadline (`ProcurementProtests.debriefing_can_follow_protest_deadline`). The "Best Value" prose inverts its own formula (`ProcurementEvaluation.best_value_prose_inverts_formula`).
- **Relocation (ch 50):** § 4.01 caps the business fixed payment at the in-lieu limit ($40,000); § 4.03 caps it at the reestablishment limit ($25,000) (`PropertyRelocation.fixed_payment_caps_conflict`).
- **Tax sale (ch 44):** agricultural land gets 180 days to redeem, but Tax Code § 34.21 gives two years (`TaxSale.county_redemption_shorter_for_ag_land`).
- **Businesses (ch 28)**
  - SOB revocation becomes final before the appeal window closes (`BusinessSOB.final_before_appeal_window_closes`).
  - Metal recyclers cannot record a sale by a minor with parental consent (`BusinessMetalRecycling.minor_with_parent_cannot_be_recorded`).
  - Junkyards started on exactly 6-1-1987 or 1-1-2010 fall in no category (`BusinessJunkyards.start_date_gaps`).
- **Storm water (ch 36)**
  - Appeals of a permit denial go to the Hearing Examiner in Part A and to Commissioners Court in Part B (`EnvironmentStormwaterPermits.denial_appeal_forum_conflict`).
  - The Part C penalty cross-reference points to the wrong section (`EnvironmentStormwaterDischarges.partC_cross_reference`).
  - The state permit number "TXR05000" is a digit short (`EnvironmentStormwaterDischarges.msgp_number_short`).
- **Roads and signs (ch 41, 42)**
  - Sec 31-C allows roads 600 ft wide; Sec 22 caps them at 120 ft (`RoadsCountyRoadLaw2.widths_disagree`).
  - The toll-road bond table gives no bond for work costing over $50,000 and up to $55,000 (`RoadsRightOfWay3.hctra_gap_exact`).
  - "Roof sign" is defined twice, in conflicting terms (`SignsHouston1.roof_defs_disagree`).
- **General (ch 1):** the county's gender rule extends only masculine words; Gov't Code § 311.012 extends every gender (`General.feminine_not_extended_by_county`).
- **Buildings (ch 40):** no server operating system satisfies both 2.01 and 3.01 of the automation spec (`BuildingsAutomationHardware.server_os_disjoint`).

These are readings of the text by a program and should be checked by someone
who knows county regulation before anything is built on them.

### Limits

- The online code is a selection. Regulations the county has not put on the site, and
  documents it only links to (1,513 links to PDFs of Court orders, 350 to agenda items),
  are not here. Where a provision is nothing but such a link, the ledger marks it
  `external` and names the document.
- "Encoded" means a block models the provision and cites it. Neither the ledger nor
  the kernel can check that the model is a faithful reading of the text.
- Only links are checked. A citation in plain words, such as "Section 4.03 of
  these Regulations", is not seen by the proofs.
- The text inside each provision is in `data/derived/harris/text.jsonl`, not in the Lean data.

### Reproduce

The site serves chapter text only to a browser session; requests made directly to its
data endpoints get "Unauthorized Access", and a headless render gets only the table of
contents. Open each chapter in a browser and save the rendered page (`document.body.innerHTML`,
with the page URL in a leading `<!-- … -->` comment) as `data/raw/harris/hc_Chapter_NN.html`.
Then:

```sh
python3 -I tools/harris.py .            # after the state corpus: it reads TxLaw/Gen
python3 -I tools/harris_coverage.py .   # the ledger; --list [N ...] prints what is uncovered
lake build TxLaw.Harris
```

## Viewer: the text beside its formalization

`viewer/` is a static page that shows each rules block next to the text it
formalizes. Click a paragraph of the statute and the Lean declarations that
formalize it light up; click a declaration and its paragraphs light up. A link
to a block can be shared (`#Rules-PE-AnimalCrueltyGrading`).

The links are found, not proved. `tools/viewer.py` reads each declaration's
comments for citations ("§ 42.092(c)", "Art. VII(A)(2)", "Sec 2e", "the
Composition clause"). A bare "(c)" is read against the section its namespace
(`S42092`) or the last section heading names. Harris County norms link to the
exact lines their `Src` records. About half of all declarations get a link. The
rest are helpers, types and theorems whose comments cite nothing.

```sh
lake env lean tools/viewer/NormsDump.lean > data/derived/harris/norms.jsonl   # after lake build
python3 -I tools/viewer.py .        # writes viewer/data (about 24 MB)
python3 -m http.server -d viewer    # then open http://localhost:8000
```

Citations of outside codes and standards (the CFR, the U.S. Code, the Texas
Administrative Code, NFPA standards, ANSI S1.4 and the meter classes and
weightings it defines) are links in the text. The table is `STANDARDS` in
`viewer/app.js`. The standards themselves are not in the corpus: many, like
ANSI S1.4, are sold, not published. `data/harris/norms/BRIEF.md` § 6a says how
a formalization treats them, and that a clause pulling in a whole code is
flagged for a decision, not formalized.

The page has to be served: a browser will not let a page opened from disk
read its data files.

## Stubs: what the law names but this project does not define

`TxLaw/Entities.lean` declares the outside things Texas law leans on (the
federal government, Congress, the fifty states and the District, Mexico and
its four border states, the Legislature and its chambers, the Governor, the two
high courts, Harris County, Houston) as **stubs**. A stub is a name, a kind,
the words the law prints for it, and a witness: the Wikipedia article that
says it exists and what it is.

The kernel takes a stub on trust, as it does a `sorry`. Unlike a `sorry`, a stub
asserts no proposition: it is data, so nothing false becomes provable, and
every use of it points at a named stub with a URL. What is proved is the
structure around the stubs:

- the land borders of the states, so "any neighboring state" has an exact
  meaning. Texas borders New Mexico, Oklahoma, Arkansas and Louisiana
  (`texas_neighbors`). Bordering is symmetric (`neighboring_symm`), there are 109
  pairs (`borders_count`), and Missouri and Tennessee border eight states each,
  the most (`most_neighbors`). The map agrees pair for pair with an independent
  list, which also counts two sea borders (Alaska–Washington, California–Hawaii)
  that are left out here. Arizona–Colorado and New Mexico–Utah meet only at
  Four Corners (`cornerOnly`).
- `tools/entities.py . check` asks Wikipedia about every witness:
  all 66 are single, existing articles (`results/entities/witnesses.csv`).
- `tools/entities.py . refs` tracks every place the corpus names a stub
  (`results/entities/refs.csv`, counts in `counts.json`). This finds 16,805
  mentions in 8,266 places, among them the federal government in 2,680
  sections, Oklahoma in 37, Louisiana in 30, and 36 phrases like "the
  adjoining state", resolved through the neighbor map. Each is a place where a
  definition is still owed. Names are matched as printed: "Colorado River",
  "Washington County" and "Gulf of Mexico" are not counted.

A Harris County norm cites a stub with `.stub "<id>"` in its `refs`
(`TxLaw/Harris/Norm.lean`), and the shard check fails if no stub has that id.
None of the 1,128 outside references the finished shards carry names an
entity alone (all are documents), so none were converted.

In the viewer, a stub's name in the text links to its witness, and "the
adjoining state" shows the states it resolves to.

```sh
lake env lean tools/viewer/EntitiesDump.lean > data/derived/entities.json
python3 -I tools/entities.py . check
python3 -I tools/entities.py . refs     # about three minutes
```
