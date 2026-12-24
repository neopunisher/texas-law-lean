# Ex parte Quincy Devon Johnson

- Court: Court of Criminal Appeals of Texas (habeas, per curiam, with a concurrence and dissents)
- Docket: WR-96,233-01 (Harris County cause 1111229-A)
- Decided: 17 September 2026
- CourtListener cluster: 10978152
- Block: `TxLaw.Rules.HS.ControlledSubstancePossession`

## Facts (from the opinions)

Arrested 5 April 2007, applicant pleaded guilty four days later, before
laboratory testing, to possession of one gram or more but less than four grams
and got five years. The field test weighed 1.1 grams. The laboratory reported
0.6 grams in February 2009 and 0.38 grams in August 2020. The concurrence and
the convicting court call the substance MDMA; Finley, J., dissenting, calls the
charge methamphetamine.

## What the court decided

Relief granted: the plea was involuntary (*Ex parte Mable*). The per curiam
states the ground only as the applicant's:

> "a lab report showing that he possessed less than the required amount of
> controlled substance to sustain the charge."

## Formalization notes

- **Only the premise is tested.** Voluntariness under *Mable* and *Brady v.
  United States* is not modelled. The block computes only that the laboratory
  weights fall below the charged band. That premise is the court's by
  implication; the per curiam applies no subsection and states no weight. The
  weights come from the separate opinions.
- Which weight is right (field or laboratory) is the dissenters' dispute and is
  not decided by the block; all three are run.
- Governing date: the offense, 5 April 2007. The block has no dated version of
  the weight ladder, so the claims read today's text and are marked stale. The bands the opinions cite
  (§ 481.116(b), (c)) are those applied here.
