# Ex parte Dickerson

- Court: Court of Criminal Appeals of Texas
- Decided: 13 April 1977 (549 S.W.2d 202)
- CourtListener cluster: 1526894
- Block: `TxLaw.Rules.CR.CriminalLimitations`

## Facts (from the opinion)

An indictment presented and filed on 12 February 1976 charged a burglary
committed on or about 29 January 1971. It alleged no tolling. Dickerson
appealed a refusal to reduce bail.

## What the court decided

The indictment showed on its face that the prosecution was barred; habeas
relief was granted and the prosecution under it dismissed.

> "The statute of limitations for the offense of burglary is five years."

Results checked:

1. Burglary: five years.
2. The indictment of 12 February 1976 was out of time.

## Formalization notes

- Governing date: the offense, 29 January 1971.
- `kind := .burglary` with no intent that changes the period.
- The hearing suggested tolling, but the indictment pleaded none; the claim is
  on the face of the indictment (`pendingDays := 0`). The pleading rule is in
  no block.
- The period is missed by 14 days.
