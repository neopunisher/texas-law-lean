# Chambers v. State

- Court: Court of Criminal Appeals of Texas
- Docket: PD-0424-19
- Decided: 6 April 2022
- CourtListener cluster: 6458082
- Blocks: `TxLaw.Rules.CR.StatementsAndSuppression`

## Facts (from the opinion)

About 10:45 p.m. on 1 April 2017 a Round Rock sergeant stopped Chambers's
pickup, saying it had no rear license plate. The dashcam video and still photos
show a paper plate on the back of the truck. Drugs were found. Chambers asked
for an art. 38.23 jury instruction and was refused.

## What the court decided

The court of appeals held no instruction was due. The Court of Criminal Appeals
reversed and remanded for a harm analysis: the video and photos affirmatively
contested the officer's account, and whether there was a plate was material to
the lawfulness of the stop.

> "The trial judge should have given the jury an Article 38.23 instruction."

Results checked:

1. The art. 38.23 instruction was due.
2. Rejected (court of appeals): no instruction was due.

## Formalization notes

- Governing date: the stop, 1 April 2017.
- `officerVersion`: no plate was there to be seen, so the officer saw a
  violation (`sawTrafficViolation := true`). `photoVersion`: the plate was
  displayed, so there was no violation and no other ground is stated.
- `contestedByEvidence := true`: the video and photographs are evidence that
  contradicts the testimony, not mere questioning. The block takes this as
  given; what it computes is materiality, whether exclusion turns on which
  version is true.
- Harm analysis is not modelled.
