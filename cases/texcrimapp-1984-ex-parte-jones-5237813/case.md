# Ex parte Jones

- Court: Court of Criminal Appeals of Texas
- Decided: 24 October 1984
- CourtListener cluster: 5237813
- Block: `TxLaw.Rules.Theft`

## Facts (from the opinion)

Indicted 1 June 1983 in district court for theft, on or about 1 May 1983, of
one moustache kit and one curl activator worth at least $5 but less than $20.
A second paragraph alleged one prior felony conviction of theft (by receiving
and concealing). No other prior was alleged. He pleaded guilty and was given
ten years, as for a third degree felony.

## What the court held

Habeas relief granted. One prior theft conviction did not make the theft a
felony (former § 31.03(d)(4)(C) asked two), nor enhance it under § 12.43 so as
to give the district court jurisdiction. Conviction set aside and the case
transferred to a county court.

> "The primary count of the indictment alleged a Class B misdemeanor."

> "The allegation of one prior felony theft did not convert the charge into a
> third-degree felony"

Results checked:

1. The charged theft is a Class B misdemeanor.
2. The judgment (a felony on one prior) is rejected.
3. Two prior theft convictions would have made it a felony.

## Formalization notes

- Governing date: the offense, 1 May 1983. The theft block has no dated rule
  before 1 September 2011, so the claims read today's text and are stale.
- Value: $10, inside the pleaded $5 to $20.
- `priorTheftConvictions := 1`, the one alleged.
- Today's Class B comes from (e)(2)(B) (under $100 with one prior); in 1983 it
  came from former (d)(2)(A) ($5 to $20 by value). Same grade, different road.
- With two priors the 1983 text gave a third degree felony; today it is a state
  jail felony, so claim 3 says only "a felony".
- Not modelled: § 12.43 (punishment of a misdemeanor with a prior felony) and
  which court has jurisdiction.
