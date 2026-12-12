# Ex parte Denbow

- Court: Court of Criminal Appeals of Texas (per curiam order, not designated for publication)
- Docket: WR-69,089-01
- Decided: 23 January 2008
- CourtListener cluster: 2941121
- Block: `TxLaw.Rules.CR.HabeasCorpus`

## Facts (from the opinion)

Denbow was convicted of possession with intent to deliver methamphetamine and
of delivery of methamphetamine and sentenced to 35 years. The convictions were
affirmed on appeal. In an art. 11.07 application he said the two convictions
arose from a single sale and so violated double jeopardy. The claim had not
been raised in the earlier proceedings.

## What the court held

The claim was not turned away for having been raised first on habeas. The
application was held in abeyance for findings on whether the violation is
clearly apparent on the face of the record and whether procedural default would
serve a legitimate state interest; if the claim is not barred on that test, the
trial court is to decide it (following *Gonzalez v. State*, 8 S.W.3d 640, 645).

> "a preliminary determination must be made as to whether the claim is barred
> from consideration because it was raised for the first time on habeas review."

Results checked:

1. A double jeopardy violation apparent on the face of the record may be
   considered on the merits in habeas, although it could have been raised on
   appeal.

## Formalization notes

- Governing date: the filing of the application, not given; after the appeal of
  August 2004. 1 June 2007 stands in.
- The claim is the court's condition: the violation is apparent on the face of
  the record (`couldHaveAppealed := true`, no new evidence), and there is no
  state interest in enforcing the default. The block has no field for either
  part of the test. Whether the condition is met was left to the trial court.
- `ground := .constitutional`; not raised and rejected on appeal.

## Analysis: the claim fails

The block answers `notCognizable`: `cognizable` lets a constitutional claim
through only if it could not have been raised on appeal or rests on new
evidence. *Gonzalez v. State* (2000) states an exception the block lacks:

> "a double jeopardy claim may be raised for the first time on appeal [10] or
> even for the first time on collateral attack [11] when the undisputed facts
> show the double jeopardy violation is clearly apparent on the face of the
> record and when enforcement of usual rules of procedural default serves no
> legitimate state interests."

The formalization follows the court's own condition and the block has no way to
express it, so this looks like a gap in the block and not a mistake by the
court. No other ground fits: a double jeopardy complaint is not one of want of
jurisdiction, an illegal sentence in the block's sense (outside the range) or
actual innocence. Suggested change (not made here): a fact for a double
jeopardy violation apparent on the face of the record, exempt from the
forfeiture rule as jurisdiction and illegal sentences are.

## Resolution (block review)

Recorded as `#disputed`: a case-law exception with no statute words. The block now lists it as not modelled.
