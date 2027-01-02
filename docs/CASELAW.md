# Case law

**Status (2026-12-11): done.** The full CourtListener dump of 2026-09-30
(55 GB, bz2) is on **gputy**, and the Texas slice was filtered there on
2026-12-11. Nothing large is kept on this Mac.

| On gputy | What |
|---|---|
| `/mnt/seagate/data/courtlistener/2026-09-30/` | the whole dump as published (courts, citations, citation-map, opinion-clusters, dockets, opinions), with `download.sh` (resumable) and `download.log` |
| `/mnt/seagate/data/courtlistener/texas-law/texas/` | the Texas slice: `texas-courts.csv`, `texas-dockets.csv` (96 MB), `texas-clusters.csv` (51 MB), `texas-opinions.jsonl.gz` (2.2 GB) |
| `/mnt/seagate/data/courtlistener/texas-law/` | a copy of `tools/fetch_caselaw.py` and `data/derived/text`, `run-filter.sh`, `filter.log`, `results/` |
| `/mnt/seagate/data/courtlistener/texas-law/old-run-bad-parse/` | the first run, discarded: it read the CSVs with Python's default dialect, but CourtListener escapes quotes with a backslash, so most rows split wrongly and only 7,346 opinions survived. The tool now reads with `escapechar="\\"`. |

Results, in `results/caselaw.json` and `results/caselaw-statute-citations.csv`
(one row per cited section), counted by `tools/caselaw_count.py`:

| | |
|---|---|
| Opinions read | 10,903,928 (all courts) |
| Texas opinions kept | 691,439 |
| Citations to sections in the current corpus | 952,360 |
| Distinct current sections cited | 20,643 |
| Citations to sections not in the current corpus | 105,730 |

The first count, written by stage 5 of `fetch_caselaw.py`, matched only the
mixed-case Bluebook form ("Tex. Penal Code Ann. § 31.03") and found 336,358
citations. Many opinions cite in capitals ("TEX. PENAL CODE ANN."), by full
name ("Penal Code section 31.03"), or name the code after the number.
`caselaw_count.py` matches all of these, in any case. It counts a number only
when "§", "section", "sec." or "art." comes just before it, and only when a
code name is within 120 characters before it or 50 after. The stage-5 result
is kept on gputy in `texas-law/results-v1/`.

The most cited current sections are Family Code § 161.001 (termination of
the parent-child relationship, 27,776), Code of Criminal Procedure art. 11.07
(habeas corpus, 18,447), art. 38.22 (statements of the accused, 9,319) and
Civil Practice and Remedies Code § 51.014 (interlocutory appeals, 9,087).
Most citations to sections no longer in the corpus are to provisions that
were moved or repealed, not to mistakes. Code of Criminal Procedure art. 42.12
(community supervision, 12,529 citations) became Chapter 42A in 2017. Former
Insurance Code art. 21.21 has 2,833, and the repealed Speedy Trial Act, art.
32A.02, has 544. 1,042 of the 1,849 sections the state-law rules blocks cite
are cited by Texas opinions, 236,568 times in all.

To refresh the results on this Mac:

```sh
rsync -a gputy:/mnt/seagate/data/courtlistener/texas-law/results/caselaw* results/
```

The filter ran in tmux on gputy (`tmux attach -t texas-filter`). A full pass of
`fetch_caselaw.py --bulk-dir` over the local files took about three hours, and
`caselaw_count.py` takes under a minute on the slice. Measured download speed
from gputy: 27 MB/s, against 0.87 MB/s from this Mac.

## Answers from Texas courts

The open questions were put to the opinions on 2026-12-11.

1. **Candidates.** `tools/caselaw_candidates.py` (run on gputy) finds, for
   each question, the opinions that cite its sections. It keeps the best 15,
   ranked by court, by how many of the question's words occur near the
   citation, by published status, and by how often the opinion is cited. It
   writes `candidates.json` and the full text of each candidate, 3,103
   opinions in all, now in `data/raw/caselaw/candidates/`. One packet per
   rules file is in `data/raw/caselaw/packets/`. 665 of the 831 open questions
   had at least one candidate.
2. **Search.** One agent per rules file (144 files, 757 questions) read the
   candidates. It recorded an answer only when a Texas court decided the
   question itself, in its holding or in necessary reasoning. The court had to
   be the Supreme Court of Texas, the Court of Criminal Appeals, or a court of
   appeals in a published opinion. No amendment since the opinion could change
   the answer. Where courts of appeals disagree and no higher court has
   decided, the question was left open.
3. **Review.** An independent agent tried to refute each ruling against the
   opinion and the amendment history. It upheld 22 of 23, correcting 7 of
   them in place (pin cites, subsequent history, holdings narrowed to what the
   court said, a missed amendment in a currency note). It rejected one: *Hooks
   v. Samson Lone Star* (Tex. 2015) only paraphrases Finance Code § 304.003(c)
   in passing and decides nothing about it, so that stub was put back.
4. **Mechanical check.** `tools/check_rulings.py` reruns
   `tools/caselaw_dump.lean`. It confirms that each ruling's `words` occur word
   for word in the cited opinion, that the court label matches CourtListener's
   court, and that no answered question keeps its stub. All 24 pass
   (`results/caselaw-rulings.csv`). Since 2027-01-01 the opinions the rulings
   quote are in git (`data/opinions/`, with each one's court in
   `index.json`; `tools/opinions.py` adds them), so anyone, and CI, can rerun
   the check without the downloaded corpus.

A ruling is a `def q_ruling : Ruling q` (see `TxLaw/Rules/Core.lean`) in place
of the `sorry` stub. The kernel cannot check a court, so a ruling is trusted
the way a citation in a brief is: the opinion is on disk, and the words are
checked against it. 11 of the 24 are from the highest courts and 13 from
courts of appeals. Three rewrote a file's definitions to follow the court
("changed"). Two (*Mancuso*, *Campbell*) were added later, by hand, when the
dated rules of `PE.RepeatFelonyOffenders` were written: each settles how an
earlier text of § 12.42 is read, and the dated rule follows it:

| Block | Question | Authority | Changed |
|---|---|---|---|
| BC.DtpaStateEnforcementPenalties | `restorationLookback` | Thomas v. State, 226 S.W.3d 697, 710 (Tex. App.—Corpus Christi 2007, pet. dism'd) |  |
| CP.CivilLimitations | `concurrentDisabilitiesNotTacking` | Gribble v. Layton, 389 S.W.3d 882 (Tex. App.—Houston [14th Dist.] 2012, pet. denied) |  |
| CP.ExemplaryDamagesCap | `excessVerdictReduced` | Zorrilla v. Aypco Constr. II, LLC, 469 S.W.3d 143 (Tex. 2015) |  |
| CP.HealthCareLiabilityCaps | `bothCapsApplyToDeathClaims` | THI of Tex. at Lubbock I, LLC v. Perea, 329 S.W.3d 548, 587 (Tex. App.—Amarillo 2010) |  |
| CP.HealthCareLiabilityCaps | `bLimitsTheInstitution` | Regent Care of San Antonio, L.P. v. Detrick, No. 19-0117, slip op. at 7–8 (Tex. May 8, 2020) |  |
| CP.SupersedeasSecurityCap | `negativeNetWorth` | G.M. Houser, Inc. v. Rodgers, 204 S.W.3d 836, 846 (Tex. App.—Dallas 2006, no pet.) |  |
| CP.SupersedeasSecurityCap | `netWorthMeaning` | G.M. Houser, Inc. v. Rodgers, 204 S.W.3d 836, 840, 845–46 (Tex. App.—Dallas 2006, no pet.) |  |
| CP.TcpaMotionTimeline | `lateRuling` | First Sabrepoint Capital Mgmt., L.P. v. Farmland Partners Inc., 712 S.W.3d 75 (Tex. 2025) (No. 23-0634, slip op. at 10-13, Apr. 25, 2025) | yes |
| CP.TheftLiabilityAct | `whoPrevails` | Glattly v. Air Starter Components, Inc., 332 S.W.3d 620, 641–42 (Tex. App.—Houston [1st Dist.] 2010, pet. denied) | yes |
| CP.TheftLiabilityAct | `excessAdditional` | Beaumont v. Basham, 205 S.W.3d 608, 620, 625 (Tex. App.—Waco 2006, pet. denied) |  |
| CR.CriminalLimitations | `aggravatedOtherwiseProvided` | State v. Schunior, 506 S.W.3d 29 (Tex. Crim. App. 2016) |  |
| CR.ReleaseBecauseOfDelay | `lateReadiness` | Jones v. State, 803 S.W.2d 712, 717 (Tex. Crim. App. 1991) |  |
| FA.SpousalMaintenance | `whoseIncome` | Wallace v. Wallace, No. 04-22-00419-CV, slip op. at 4–6 (Tex. App.—San Antonio Feb. 28, 2024) |  |
| FI.UsuryCeilings | `writtenGetsWeekly` | Threlkeld v. Urech, 329 S.W.3d 84, 89 (Tex. App.—Dallas 2010) |  |
| GV.ComputationOfTime | `yearsCountedAsMonths` | Salahat v. Kincaid, 195 S.W.3d 342, 343-44 (Tex. App.—Fort Worth 2006, no pet.) |  |
| GV.ComputationOfTime | `whichIsTheFirstDay` | Ex parte Vieira, No. PD-0690-22, slip op. at 9-10 (Tex. Crim. App. Sept. 27, 2023) |  |
| GV.PromptPaymentAct | `politicalSubdivisionDispute` | State v. Mid-South Pavers, Inc., 246 S.W.3d 711, 732 (Tex. App.—Austin 2007) |  |
| GV.PublicInformationDeadlines | `dateRequested` | Olibas v. Gomez, 242 S.W.3d 527, 533 (Tex. App.—El Paso 2007) |  |
| PE.DwiGrading | `remoteFinalUnderD` | Getts v. State, 155 S.W.3d 153, 156-57 (Tex. Crim. App. 2005) |  |
| PE.RepeatFelonyOffenders | `dReach1994` | State v. Mancuso, 919 S.W.2d 86, 89-90 (Tex. Crim. App. 1996) |  |
| PE.RepeatFelonyOffenders | `felonyInFormerA` | Campbell v. State, 49 S.W.3d 874, 878 (Tex. Crim. App. 2001) |  |
| PR.SecurityDeposit | `presumptionRebuttable` | Shamoun v. Shough, 377 S.W.3d 63, 72 (Tex. App.—Dallas 2012, pet. denied) |  |
| TN.TextingWhileDriving | `fGradeFor1241` | Childress v. State, 784 S.W.2d 361, 365 (Tex. Crim. App. 1990) |  |
| Theft | `whichGradeGoverns` | Earls v. State, 707 S.W.2d 82, 86-87 (Tex. Crim. App. 1986) | yes |

What was not answered, and why, is in the workflow's per-question reports. The
common reasons are these. No opinion cites the section; this covers most
special-district and fee templates, and the 166 questions with no candidate.
Opinions cite the section only for a general canon, such as Gov't Code
§ 311.026. Only Attorney General opinions address it. The text has been
amended since the deciding opinion.

Two questions were decided against the file, but the rewrite was too large for
the agent to make safely, so the stubs stay:

- `CR.CriminalLimitations.yearIs365Days`: *Ex parte Vieira* (Tex. Crim. App.
  2023) counts limitation periods in calendar years, so a two-year period
  across a leap year is 731 days. The file counts 365 days a year
  (`Period.days`).
- `BC.DtpaDamagesAndNotice.courtAbatementNeedsTimelyPlea`: *Hines v. Hash*
  (Tex. 1992) fits the assumed answer, but it read § 17.505 before the 1995
  amendment added the plea in abatement.

## Answers from the statute itself (2027-01-01)

Many open questions were never for a court: another provision, or the words of
the provision itself, decide them. Such a question gets a `StatuteAnswer`
(`TxLaw/Rules/Core.lean`) in place of its stub, quoting the provision;
`tools/check_rulings.py` checks the words against `data/derived/text`.

It is a reading of the text, not a holding, so the bar is high: no competent
lawyer would argue the other side once shown the words. Each answer was drafted
by one model and attacked by another, and closed only if the attack failed. A
court that reads the provision otherwise wins: record the `Ruling` and delete
the `StatuteAnswer`.

The commonest source is Gov't Code § 311.014 (a period whose last day is a
Saturday, Sunday or legal holiday runs on to the next day that is not), then
the other rules of construction in chapter 311.

## Where to look first (2027-01-01)

`results/caselaw-triage.csv` sorts the 2,500 state questions then open by what
would settle each, and by theme. It is a model's estimate, made without
research, so use it to choose work, never to close a question.

| Would settle it | Questions | Work |
|---|---|---|
| Another statute provision | 163 (70 of them § 311.014) | Read the statute |
| The provision's own words | 239 | Read the statute |
| A court has likely decided it | 195 | Read opinions |
| A court may have decided it | 420 | Read opinions, fewer hits |
| Unlikely to be litigated | 1,483 | Leave open |

The themes with the most questions are time periods (392), lists and
definitions (322), amounts (317) and conflicts between provisions (231).
Weekend and holiday deadlines (149) are the cheapest: one section of the Code
Construction Act reaches nearly half.

The first campaign on this sorting (2027-01-01) read the first three rows,
597 questions. Each proposed answer was attacked twice.

| | Read | Closed |
|---|---|---|
| Statute words (first two rows) | 402 | 202 |
| Court opinions (third row) | 195 | 76 |

It also found rules that computed the wrong result, which is why the
contradicted rows are worth reading first. The 420 "may have decided" questions
have not been read.

## Answers from the Attorney General (2026-12-11)

Attorney General opinions persuade courts but do not bind them (*City of Houston
v. Clark*, 197 S.W.3d 314, 324 (Tex. 2006)). So an answer is recorded as an
`AgOpinion` (`TxLaw/Rules/Core.lean`) next to its question, the `Settled` stub
stays, and no definition changes to follow it. `agrees` says whether the
Attorney General reads the text as the block assumes.

`tools/ag_candidates.py` uses the same citation matcher to find, for each open
question, the 23,005 AG opinions (`data/raw/ag-opinions/`, from `docs/SOURCES.md`)
that cite its sections: 541 of the 1,063 open questions have at least one. The
192 Houston questions were left to the Houston session. For the other 349, one
agent per batch of about 15 questions read the candidates and recorded an
answer only when an opinion decides that question, about text not changed
since in a way that matters. A second agent per batch then tried to refute
each record. `tools/check_rulings.py` checks each record's `words` against the
opinion (`--quote-ag ID "words"` checks one quote).

Four are answered, all as the blocks assume:

| Question | Opinion | Answer |
|---|---|---|
| `AL.AlcoholHoursOfSale.mixedPartialLateHours` | JM-577 (1986) | a smaller county adopts all of the (c) extended hours or none |
| `LA.ChildLaborHours.minAgeExceptions` | JC-0309 (2000) | only occupations the chapter exempts escape the under-14 bar; a provision that regulates one is not an exception |
| `PR.PersonalPropertyExemption.aggregateIsACap` | DM-125 (1992) | the § 42.001(a) limit applies to the property claimed, not to everything owned |
| `TX.HomesteadAppraisalCap.f2OnlyIfIsIff` | GA-0805 (2010) | a rebuilt homestead that is larger or better is a new improvement under (f)(2) |

The other 345 have candidates that only cite a section in passing, apply a
general canon (most often Gov't Code § 311.026 or § 311.016) to another
statute, or match only the section number in a different code. AG opinions
mostly answer questions about officials' powers and public money; the open
questions here are mostly about how to count days and resolve close cases.

## What it would add

1. **Case-to-statute references.** Which sections Texas courts actually cite,
   how often, and which citations name a section that no longer exists
   (`results/caselaw-statute-citations.csv`).
2. **Answers to the open questions.** Rules files mark each question the text
   does not settle as an `OpenQuestion`, with a `sorry`-proved `Settled`
   theorem in `namespace CaseLaw` (see `TxLaw/Rules/Core.lean`). Case law is how
   each one gets answered: replace the `sorry` with a citation and keep the
   assumed reading, or rewrite the definition to the reading the courts adopted.

List every open question with:

```sh
grep -rn "theorem .*: Settled" TxLaw/Rules
```

## Sources

| Source | Status | Notes |
|---|---|---|
| CourtListener bulk data (Free Law Project) | **Use this** | Public S3 bucket, quarterly dumps, no account. Opinions are one nationwide file. |
| CourtListener REST API | Alternative | Can filter to Texas courts server-side, so far less transfer. Needs a free account and API token, which a person must create; put it in `COURTLISTENER_TOKEN`. Rate-limited. Not scripted here. |
| Caselaw Access Project (static.case.law) | **Do not crawl** | Its robots.txt is `Disallow: /`. Its Hugging Face mirror is a possible substitute; not checked. Coverage ends around 2019 anyway. |
| Vaquill API | Not used | Has Texas case law behind an API key. |

## Measured on 2026-12-10

Files of the 2026-09-30 dump, `https://com-courtlistener-storage.s3-us-west-2.amazonaws.com/bulk-data/`:

| File | Size | Used for |
|---|---|---|
| `courts-2026-09-30.csv.bz2` | < 1 MB | Texas court ids (703 courts, most of them local trial courts; the appellate ones are `tex`, `texcrimapp`, `texapp`, `txctapp1`–`txctapp15`, `texbizct`) |
| `dockets-2026-09-30.csv.bz2` | 5.14 GB | case → court |
| `opinion-clusters-2026-09-30.csv.bz2` | 2.47 GB | opinion → case |
| `opinions-2026-09-30.csv.bz2` | 55.25 GB | opinion text, every US court |

Download speed from the bucket here: 0.87 MB/s over a 100 MB test. At that
rate the three large files take about **20 hours**. The script streams them:
each is decompressed as it arrives and only Texas rows are written, so disk use
is the Texas slice only (likely a few GB), not 63 GB.

## How to run it

```sh
# end-to-end test on the first 4 MB of each file (a minute):
python3 -I tools/fetch_caselaw.py . --sample-mb 4

# the real run, in the background (about 20 hours at 0.87 MB/s):
nohup python3 -I tools/fetch_caselaw.py . > data/raw/caselaw/run.log 2>&1 &
```

Each stage writes its output when it finishes and is skipped on a rerun, so an
interrupted run resumes at the stage it was in (a stage itself restarts from
the beginning of its file).

## What was tested

- Courts stage, against the real file: 703 Texas courts found.
- Dockets and clusters stages, on 4 MB samples: rows read and filtered.
- Citation finder and corpus check, on a synthetic opinion: all seven citation
  forms found (`Tex. Penal Code Ann. § 31.03(e)(4)`, `Tex. Civ. Prac. & Rem. Code
  Ann. § 16.003`, `Tex. Code Crim. Proc. Ann. art. 12.01(1)`, `Tex. Gov't Code
  § 311.014`, `Tex. Const. art. I, § 10`, `Tex. Health & Safety Code Ann.
  § 481.121(b)(1)`), and the repealed `Tex. Fam. Code § 14.05` correctly
  reported as not in the current corpus.

**Not tested:** the join from opinion to cluster to docket on real data. The
samples are the first rows of each file, which belong to different cases, so
the sample run keeps no Texas opinions. The first real run should be watched
until the opinions stage reports Texas opinions kept.

## Limits to expect

- A citation to a section that is not in the corpus is usually not an error:
  the opinion may cite the statute as it read years ago, or before
  recodification. Compare the opinion date with the section's history.
- Citations written as "section 31.03 of the Penal Code", or with an
  unofficial abbreviation, are not found by the finder.
- Older opinions lack plain text; the script falls back to the HTML or Harvard
  XML columns.

## Case law as tests (2026-12-11)

`tools/select_cases.py`, run on gputy against `texas/`, writes
`selection/candidates.csv` and the candidate opinions' text; copy them to
`data/raw/caselaw/selection/` (not committed). It can run while the opinions
file is still being written: it reads the gzip stream as far as it goes.

```sh
python3 -I tools/case.py blocks /tmp/blocks.json && scp /tmp/blocks.json tools/select_cases.py gputy:/mnt/seagate/data/courtlistener/texas-law/tools/
ssh gputy 'cd /mnt/seagate/data/courtlistener/texas-law && python3 -I tools/select_cases.py texas tools/blocks.json selection'
rsync -a gputy:/mnt/seagate/data/courtlistener/texas-law/selection/ data/raw/caselaw/selection/
```

First run: 127,927 of the Texas opinions (the filter was a third of the way
through), 152 high-court opinions citing a block's primary sections at least
twice, 165 (opinion, block) pairs across 41 blocks. Formalized cases are in
`cases/`; see `cases/INDEX.md`.
