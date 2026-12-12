# Knapp v. State

- Court: Court of Criminal Appeals of Texas
- Docket: No. 46226
- Decided: 3 July 1973 (504 S.W.2d 421)
- CourtListener cluster: 1730944
- Block: `TxLaw.Rules.CR.CriminalLimitations`

## Facts (from the opinion)

Knapp, a member of the Texas House, requisitioned $1,200 in postage stamps
belonging to the State, had them mailed to him in Amarillo in May 1970, and
traded them for a pickup truck. He was convicted of felony theft. The court
charged the jury that the State could prove any date before the indictment
within five years of its filing. The indictment's filing date is not given.

## What the court decided

Among many rulings, the five-year charge was right:

> "was a necessary charge for the guidance of the jury under the facts of this case and a correct statement of the law under Article 12.03"

Results checked:

1. This theft carried a five-year limitation.
2. Theft, apart from any special clause for public servants: five years.

## Formalization notes

- Governing date: the offense, May 1970 (25 May, the day the stamps were mailed).
- `publicServant := true`: a legislator, stamps of the State, drawn on his own
  requisition for the expenses of his office. Today's art. 12.01(2)(B) asks
  for government property over which the servant "exercises control in an
  official capacity"; reading these facts into it is a judgment.
- Claim 1 fails: the block gives ten years, under art. 12.01(2)(B). That clause
  is not in the 1970 article the court applied (former art. 12.03, five years
  for theft); art. 12.01 has been amended since 1973. This is a change in the
  law, not an error of the court or of the block, and there is no dated rule.
  Claim 1 is left as the court stated it.
- Claim 2 sets `publicServant := false` only to show that the clause is the
  whole difference.
- Venue, sufficiency and extraneous offenses are in no block.
