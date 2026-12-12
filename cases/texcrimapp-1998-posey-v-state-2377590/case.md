# Posey v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 25 March 1998 (966 S.W.2d 57)
- CourtListener cluster: 2377590
- Block: `TxLaw.Rules.CR.JuryChargeAndPunishment`

## Facts (from the opinion)

Posey was stopped on 7 November 1993 driving another person's Jaguar and was
convicted of unauthorized use of a motor vehicle. His witnesses said a man named
Yates gave him the keys. He neither requested a mistake-of-fact instruction nor
objected to its absence. The court of appeals found egregious harm and
reversed.

## What the court decided

Court of appeals reversed; conviction affirmed. There is no duty to instruct on
an unrequested defensive issue, so there was no error and *Almanza* does not
apply.

> "We hold Article 36.14 imposes no such duty."

## Formalization notes

- `subject := .defensiveIssue` (mistake of fact, Penal Code § 8.02),
  `requested := false`, `raisedByEvidence := true` (as the court of appeals
  found).
- The block's `mustGiveUnasked` is itself drawn from Posey, so this checks that
  the block states the holding on the facts, not an independent reading of
  art. 36.14.
- Trial date: not stated; 1994 stands in.
- The checker marks both claims *stale*: `isError` takes no date, and art. 37.07
  was amended after the offense. Those amendments concern punishment, not the
  art. 36.14 duty applied here.

Not legal advice.
