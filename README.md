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
- Session laws, the Texas Administrative Code, and case law are not here.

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
