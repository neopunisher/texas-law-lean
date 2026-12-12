# Phifer v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 11 April 1990 (787 S.W.2d 395)
- CourtListener cluster: 1639411
- Block: `TxLaw.Rules.PE.RepeatFelonyOffenders`

## Facts (from the opinion)

Driving while intoxicated on 2 November 1986 after at least two prior DWI
convictions (art. 6701l-1, V.A.C.S.). The indictment also alleged prior
convictions for burglary and arson, the burglary conviction having become final
before the arson was committed. The jury found these true and assessed 45
years. The Dallas Court of Appeals reversed.

## What the court held

Reversed. The DWI statute's own enhancement provisions bar use of prior DWI
convictions under Chapter 12, but not of other felonies. The DWI is a third
degree felony for Chapter 12 (§ 12.41(1)), and the burglary and arson support
§ 12.42(d).

> "These latter convictions were not for DWI and were not available for use under the special enhancement provisions of the DWI statute, but were available for enhancement pursuant to Sec. 12.-42(d)."

Results checked:

1. Life, or 25 to 99 years, under § 12.42(d).
2. The 45-year sentence is within it.
3. Court of appeals (rejected): no enhancement.

## Formalization notes

- Governing date: the offense, 2 November 1986.
- `grade := .third` is the court's § 12.41(1) classification (no block computes
  § 12.41). § 12.42(d) applies to any felony grade here.
- The burglary and arson dates are not given; only their order is. They are set
  to satisfy the stated order.
- The prior DWI convictions are left out of `priors`: the court held them
  unavailable. The block has no rule about special enhancement statutes.
- `PE.DwiGrading` starts its dated rules in 2000 and reads § 49.09, not art.
  6701l-1, so it was not used.
- The claims read today's § 12.42 (stale); (d)'s range is unchanged since 1983.
