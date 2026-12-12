# Ex parte Pousson

- Court: Court of Criminal Appeals of Texas (en banc)
- Decided: 11 June 1980 (599 S.W.2d 820)
- CourtListener cluster: 1631141
- Blocks: `TxLaw.Rules.CR.PleasAndWaivers`, `TxLaw.Rules.CR.HabeasCorpus`

## Facts (from the opinion)

In June 1976 Pousson was convicted on guilty pleas of attempted capital murder,
aggravated kidnapping and felony theft (offenses of 15 October 1975). By
art. 11.07 applications he claimed that all three indictments were
fundamentally defective and that counsel was ineffective for letting him plead
to them. The theft indictment did not allege that the car was taken without the
owner's effective consent.

## What the court held

The attempted capital murder and kidnapping indictments were not fundamentally
defective. The theft indictment was: relief granted in that cause and the
prosecution ordered dismissed. The ineffective-assistance claim was rejected.

> "we held that this omission renders a theft indictment fundamentally defective."

## Formalization notes

- Only the theft ground is formalized as a claim. Whether an indictment states
  an offense is not computed by any block, so the other two rulings are not
  tested.
- The theft indictment is `missingElement`, presented in the October Term 1975
  (15 October 1975 stands in) with no objection before the plea.
- `ground := .jurisdiction`: a fundamentally defective indictment, as then
  understood, gave no jurisdiction. `couldHaveAppealed := true`: the defect is
  on its face.
- Filing day of the application is not stated; 1 January 1980 stands in.

## Analysis

Both claims hold: before art. 1.14(b) (1 December 1985) a defect of substance
could be raised at any stage, after a guilty plea included.
