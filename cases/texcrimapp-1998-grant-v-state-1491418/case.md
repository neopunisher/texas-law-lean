# Grant v. State

- Court: Court of Criminal Appeals of Texas (en banc)
- Docket: 684-97
- Decided: 24 June 1998 (970 S.W.2d 22)
- CourtListener cluster: 1491418
- Block: `TxLaw.Rules.CR.PleasAndWaivers`

## Facts (from the opinion)

An information charged evading arrest, alleging flight from "Officer Lawson".
The evidence showed "Lieutenant Craig Lawson". Grant did not object to the
information before trial; at trial he moved for a directed verdict on the
ground of a fatal variance ("Officer" not being proved as Lawson's first name).

## What the court decided

The court of appeals found a fatal variance and acquitted. The CCA reversed:
there is no variance, only a first name missing from the information
(art. 21.07), a defect forfeited for want of a pretrial objection.

> "This missing first name is a defect that was waived under Studer when appellant
> failed to object."

Results checked:

1. The missing first name is forfeited.
2. It cannot be raised on appeal (the court of appeals' acquittal rests on it).

## Formalization notes

- Governing date: the offense date is not stated; the appeal shows a trial in
  the mid-1990s. 1 January 1995 stands in for presentment (any date from
  1 December 1985 gives the same result).
- The motion for directed verdict is entered as an objection made on the day of
  trial, which art. 1.14(b) treats as too late.
- `defect := .form`: a missing first name is not an element. The result is the
  same if it is read as substance.
- Whether "Officer" was a title or an allegation of a first name is the court's
  reading of the information; the block does not compute it, and variance law is
  not modelled. The claims test only the forfeiture.
- Not legal advice.
