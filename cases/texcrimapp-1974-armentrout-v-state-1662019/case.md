# Armentrout v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 13 November 1974
- CourtListener cluster: 1662019
- Block: `TxLaw.Rules.CR.JuryChargeAndPunishment`

## Facts (from the opinion)

Armentrout shot Dilley on 23 September 1972 and was tried from 8 January 1974
for murder. The question of malice was submitted at the punishment stage. The
charge told the jury to write "with" if it found malice beyond a reasonable
doubt and "without" if it found no malice beyond a reasonable doubt, and gave
him no benefit of the doubt. He made a timely written objection. He testified
that the deceased came up cursing, jerked open his car door and struck his arm.

## What the court held

Reversed and remanded.

> "the court erred in failing to respond to appellant"

(the sentence goes on: his timely presented written objection). The State's
argument that any error did not matter because murder without malice was not
raised was rejected: the evidence raised it.

Results checked:

1. The written objection preserved the complaint.
2. The charge was error.

## Formalization notes

- `subject := .lawOfTheCase`: the burden of proof on an issue submitted.
- `raisedByEvidence := true`: the defendant's testimony above, and the trial
  court itself submitted the malice issue. The court also decided this point,
  against the State; the block takes it as an input and does not decide whether
  evidence raises an issue.
- `requested := true`: the objection.
- The block leaves the harm of a preserved pre-1985 error that is not
  fundamental to be weighed (`reversal` gives `none`), so the reversal itself is
  not claimed.
- Not tested: the hearsay ruling for a new trial; the art. 1257c complaint the
  court did not reach.
- Governing date: the trial, 8 January 1974, which fixes the form of objection
  art. 36.14 required.

## Stale claims

The second claim (`isError`) is marked *stale* (undated; arts. 36.14 and 37.07
amended since). The preservation claim uses the dated rule and is not.

Not legal advice.
