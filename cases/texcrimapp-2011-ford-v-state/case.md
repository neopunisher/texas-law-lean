# Ford v. State

- Court: Court of Criminal Appeals of Texas
- Docket: PD-0440-10 · Decided: 2 February 2011
- CourtListener cluster: 2279950
- Block: `TxLaw.Rules.PE.RepeatFelonyOffenders`

## Facts (from the opinion)

A jury convicted Ford of failing to comply with sex-offender registration
requirements, "a third-degree felony offense, under the facts of this case". It found
a prior failure-to-register conviction (Code Crim. Proc. art. 62.102(c)) and a prior
felony conviction for arson, and sentenced him to 25 years and a $5,000 fine; the
judgment called the conviction a first-degree felony. The Waco court of appeals held
that art. 62.102(c) raised the offense to a second-degree felony, so the arson prior
put him in the first-degree range under § 12.42(b).

## What the court said

Reversed. Art. 62.102(c) "does not increase the level of the offense; it increases the
applicable punishment range to the next highest felony." Ford's prior failure-to-register
conviction "increased only the punishment level that applied to the primary,
third-degree felony offense."

Claims: § 12.42(b) does not apply; the first-degree range was not authorized (CCA);
first-degree range under § 12.42(b) (court of appeals, reversed — should fail).

## Formalization notes

- Offense date not in the opinion (court of appeals decided in 2010); 1 January 2008 chosen.
- `grade := .third`: the field is the offense's category "before any enhancement",
  which is what the CCA held.
- Only the arson prior is entered. The earlier registration conviction operates through
  art. 62.102(c), which the block does not model, so neither its effect (second-degree
  punishment) nor its interaction with § 12.42(a) is computed here. The block gives
  § 12.42(a), second degree, on the arson prior alone; the CCA remanded without
  stating the range, so that is not claimed.

## Analysis

All claims are stale: the block has no dated rules and § 12.42 was amended after the governing date (in every case at least by Acts 2025, H.B. 1422 and S.B. 1610, eff. 1 September 2025). The CCA's claims hold and the court of appeals' (reversed) result fails, as expected. The governing text for an offense around 2008 had former § 12.42(a)(3) for third degree with a prior; H.B. 3384 (2011) renumbered it to (a) without changing it in substance.
