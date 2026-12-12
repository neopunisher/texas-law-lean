# Wheat v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 30 April 1969 (442 S.W.2d 363)
- CourtListener cluster: 1762016
- Block: `TxLaw.Rules.CR.CriminalLimitations`

## Facts (from the opinion)

Wheat's burglary sentence was enhanced to life with two prior burglaries. The
Dallas conviction became final on 31 August 1954 (sentence dated back to 15
April 1954). The Harrison County indictment, filed 5 August 1959, alleged a
burglary on or about 5 June 1959. Wheat argued that, the State not being bound
by the alleged date, that burglary could have been committed any time in the
five years before the indictment, so between 5 and 31 August 1954.

## What the court decided

Affirmed. The five-year window was conceded to reach back to August 1954, but
Wheat is presumed to have been in jail on the Dallas charge until 31 August,
so the second burglary came after the first conviction:

> "ranges from August 5, 1954, to August 31, 1954."

Results checked:

1. Burglary: five years from commission.
2. On limitation alone, a burglary on 5 August 1954, or one the day before the
   first conviction became final, could still be charged on 5 August 1959.
3. The alleged date, 5 June 1959, was in time.

## Formalization notes

- Governing date: the second prior's indictment, 5 August 1959.
- `kind := .burglary` with no intent that changes the period.
- The block counts 365 days to the year (`yearIs365Days`), so its window opens
  on 5 August 1954, as the appellant put it. By calendar years, leaving out
  both end days (art. 12.04), 4 August 1954 would also be in time. No claim is
  made about that day.
- The ground that decides the appeal (confinement, under former art. 768) is in
  no block. The claims test only the window the court worked from.
