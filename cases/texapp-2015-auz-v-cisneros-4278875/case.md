# Auz v. Cisneros

- Court: Fourteenth Court of Appeals, Houston, No. 14-13-00989-CV (CourtListener
  lists the cluster under the Supreme Court)
- Decided: 27 August 2015
- CourtListener cluster: 4278875
- Block: `TxLaw.Rules.CP.CommonClaims` § 4 (proof of a fee, `FeeProof`)

## Facts (from the opinion)

Cisneros sued Auz for breach of a written agreement to pay $167,000 and sought
fees under § 38.001 by summary judgment. His only evidence was his trial
counsel's affidavit: $675 an hour, 30 hours, $20,250, and a general description
of eight categories of work. No time records; no time per category; no dates.
The trial court granted the fees.

## What the court held

Reversed as to fees and remanded: the evidence did not conclusively prove
reasonable and necessary fees.

> "Cisneros did not comply with the requirement that he present proof as to how
> much attorney time was devoted to these eight categories."

Results checked:

1. The fee proof is insufficient.
2. (rejected) The trial court's summary judgment for $20,250.

## Formalization notes

- `timeSpent := false`: a 30-hour total with nothing per category. The block has
  no field for a bare total, so this carries part of the holding;
  `whenDone := false` (the court: it could not tell when the work was done)
  would alone give the block's answer.
- The block computes sufficiency, not the summary-judgment standard
  ("conclusively proved").
- §§ 38.003-.004 (presumption and judicial notice), which the court discusses,
  are not modelled.
