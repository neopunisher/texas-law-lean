# Coronado v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 10 June 1981
- CourtListener cluster: 1739437
- Blocks: `TxLaw.Rules.CR.HabeasCorpus`, `TxLaw.Rules.CR.PleasAndWaivers`

## Facts (from the opinion)

A jury convicted the appellant of delivering cocaine and assessed 25 years in
the Department of Corrections. While his direct appeal was pending he filed an
application under art. 11.07 in the trial court, alleging among other things
that the indictment was fundamentally defective. The trial court found it had
no jurisdiction under art. 11.07 because the conviction was on appeal, and
forwarded the papers. On the date alleged, cocaine was not specifically named
in a penalty group of the Controlled Substances Act.

## What the court held

The trial court was right: there was no final conviction, so the art. 11.07
application was not properly before the court (it was treated as a motion to
advance the appeal). On the direct appeal the indictment failed to state an
offense; the judgment was reversed and the indictment dismissed.

> "A conviction is not final for the purposes of Art. 11.07, supra, until the direct appeal has been decided."

## Formalization notes

- Filing day: not stated, only that it was during the appeal. 1 January 1981
  stands in. No result here depends on it before 1 September 1995.
- `appealOpen := true` is the fact that the appeal was pending.
- The indictment: the opinion says the drug was not specifically named in a
  penalty group, so an essential description was missing (`missingElement`).
  The day it was presented is not stated; it was before the trial, so before
  1 December 1985 whatever it was. 1 January 1979 stands in. No objection is
  recorded; the court raised the defect itself.

## Analysis

Both claims hold.
