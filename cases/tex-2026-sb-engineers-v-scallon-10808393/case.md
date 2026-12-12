# S&B Engineers & Constructors, Ltd. v. Scallon Controls, Inc.

- Court: Supreme Court of Texas
- Docket: 24-0525
- Decided: 13 March 2026
- CourtListener cluster: 10808393
- Block: `TxLaw.Rules.BC.SalesDepositAndLimitations`

## Facts (from the opinion)

Sunoco hired S&B to design and install a refinery safety system; Scallon
supplied and programmed a fire-suppression system. Workers were injured in
January 2015 when it discharged. S&B and Sunoco settled with the workers in May
2019; Zurich, Sunoco's insurer, paid $400,000. Sunoco nonsuited its claims
against Scallon in December 2021 and Zurich intervened the next day, asserting
them by subrogation. The court of appeals held Zurich's claims time-barred.

## What the court decided

Reversed. Contract and warranty claims have four years (§ 2.725(a)); indemnity
claims accrue when the indemnitee's liability becomes fixed by settlement or
judgment; Zurich intervened less than three years after the settlement.

> "Zurich's claim is not time-barred."

Results checked:

1. Zurich's December 2021 intervention is timely under the four years.

## Formalization notes

- Governing date: the intervention, December 2021.
- Months are `year * 12 + (month - 1)`. `breachAt` is the month of accrual,
  May 2019. That indemnity claims accrue at settlement is case law (Noble
  Energy v. ConocoPhillips) the block does not model; it is supplied as the
  accrual month. The block computes the four-year period from it. Measured
  from the January 2015 accident the claim would be late (third statement),
  so the accrual month decides the case.
- `kind := .other`: an indemnity claim, not a breach-of-warranty accrual at
  tender.
- Not modelled: the express-negligence doctrine, proportional indemnification,
  chapter 33, subrogation.

Not legal advice.
