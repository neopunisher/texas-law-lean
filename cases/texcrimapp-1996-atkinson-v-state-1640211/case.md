# Atkinson v. State

- Court: Court of Criminal Appeals of Texas (en banc)
- Docket: 0248-94
- Decided: 1 May 1996 (923 S.W.2d 21)
- CourtListener cluster: 1640211
- Block: `TxLaw.Rules.CR.StatementsAndSuppression`

## Facts (from the opinion)

Atkinson was convicted of DWI partly on a breath analysis. Art. 6701l-5, § 3,
made an analysis valid only if performed under Department of Public Safety
rules, which then required continuous observation of the person for 15 minutes
before the test. The evidence at trial raised a fact issue whether the
technician had done so (the officer had his back to Atkinson for a moment).
Atkinson asked for a jury instruction under art. 38.23; it was refused as a
comment on the weight of the evidence.

## What the court held

The requested instruction was no comment on the weight of the evidence and the
trial judge should have given it. The judgment below was vacated and remanded
only for a harm analysis under art. 36.19.

> "the Court of Appeals did not err to hold that the trial judge should have included it in his charge to the jury."

Results checked:

1. The breath result is excluded if the observation rule was broken, not if it
   was kept.
2. On the contested evidence, the jury had to be instructed.

## Formalization notes

- The test date is not given; it was before the observation rule changed on
  30 November 1990. 1 January 1990 stands in.
- A breach of the rule is `brokeStatute := true`: the statute itself required
  testing by the rules (footnote 1 of the majority, which rejects the State's
  argument that only an agency rule was broken). The dissent would have held
  that the breach goes to weight, not legality.
- The test follows a DWI arrest (`incidentToLawfulArrest := true`); the
  lawfulness of the arrest was not in question.
- Not checked: the harm standard of art. 36.19 (no degree of harm was found).
- Not legal advice.
