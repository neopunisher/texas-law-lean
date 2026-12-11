# Bullock v. State

- Court: Court of Criminal Appeals of Texas
- Docket: PD-1453-15
- Decided: 14 December 2016 (509 S.W.3d 921)
- CourtListener cluster: 5447724
- Block: `TxLaw.Rules.Theft`

## Facts (from the opinion)

"One day in September 2013" Bullock got into the cab of an eighteen-wheel
furniture delivery truck, started and revved the engine (the air brake kept it
from moving), and ran when confronted. "The State charged appellant with
third-degree-felony theft of the truck, property worth at least $20,000 but
not more than $100,000, enhanced by two prior felony convictions. See Tex.
Penal Code § 31.03(a), (e)(5) (West 2014)." A jury convicted him of theft, "a
third-degree felony".

## What the court decided

The holding is that he was entitled to a lesser-included instruction on
attempted theft (reversed and remanded for harm analysis). The grade is stated
as background.

Results checked:

1. Theft of property worth $20,000–$100,000: third-degree felony under the
   text in force in September 2013.
2. The same for punishment (no (f) circumstance).

## Formalization notes

- Governing date: September 2013, day not given; 1 September 2013 is used.
  The text in force all that month is the block's `v2011` version (the 2015
  amendment, H.B. 1396, took effect 1 September 2015), so the day does not
  matter.
- `value := 20_000_00`: the charge alleged $20,000 to $100,000; the exact
  value is not in the opinion. Any value in that range is third degree under
  `v2011`. (Under today's text $20,000 would be a state jail felony; the dated
  rule avoids that.)
- The two prior felony convictions enhance punishment under § 12.42, which the
  block does not model; they are not prior *theft* convictions so far as the
  opinion says, so `priorTheftConvictions` is 0.
