# Gonzales v. State

- Court: Court of Criminal Appeals of Texas
- Docket: PD-0337-09
- Decided: 24 February 2010 (304 S.W.3d 838)
- CourtListener cluster: 1762748
- Block: `TxLaw.Rules.PE.SexualOffenses`

The same opinion is also in the sample as clusters 2943878 and 2943877; this
directory covers all three.

## Facts (from the opinion)

Gonzales was convicted of two counts of aggravated sexual assault against his
eight-year-old daughter: the jury found he had both anal (Count I) and vaginal
(Count II) intercourse with her during a single incident. The offenses are
alleged to have occurred in July 2005. The court of appeals held the two counts
were the same offense for double jeopardy and set aside Count II.

## What the court held

On the State's petition the CCA reversed that part: anal and vaginal
penetration are separate offenses, so both convictions stand.

> "Penetration of the anus constitutes a discrete act from penetration of the
> sexual organ, even if they occur within a short period of time."

(The appellant's petition, about a hearing on a motion for new trial over a
denied continuance, is procedural and is not tested.)

Results checked:

1. Each count is aggravated sexual assault, first degree.
2. The two penetrations are two offenses.
3. Rejected (court of appeals): they are one offense.

## Formalization notes

- Governing date: 15 July 2005 (the opinion says July 2005).
- One `Facts` value per count, each with only that count's act.
- `kin := .ancestorOrDescendant` (daughter). The father's age is not stated;
  `monthsActorOlder := 240` stands for "much older". Neither changes a result
  under § 22.021.
- `separateOffenses` in the block was written from this holding (it cites
  *Gonzales*), so claims 2 and 3 are regression tests of that definition, not
  an independent check of it.
- Double jeopardy itself is not modelled; the block gives the unit of
  prosecution only.
