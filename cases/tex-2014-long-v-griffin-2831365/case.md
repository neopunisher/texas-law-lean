# Long v. Griffin

- Court: Supreme Court of Texas (per curiam), No. 11-1021
- Decided: 25 April 2014 (442 S.W.3d 253)
- CourtListener cluster: 2831365
- Block: `TxLaw.Rules.CP.CommonClaims` § 4 (proof of a fee, `FeeProof`)

## Facts (from the opinion)

The Griffins sued the Long Trusts over oil and gas agreements. In 2001 their
attorney filed a fee affidavit: two attorneys spent 644.5 hours (300 and
344.50) at stated hourly rates, for $100,000; categories of work were stated
generally (discovery, pretrial hearings, summary judgment motions, a 4.5-day
trial); 30% was put on the assignment claim. No evidence showed the time spent
on specific tasks. On remand the trial court awarded $30,000 and the court of
appeals affirmed.

## What the court held

The evidence is legally insufficient under the lodestar method; remanded to
redetermine fees.

> "no evidence indicates the time expended on the"

Results checked:

1. The fee proof is insufficient.
2. (rejected) The court of appeals: sufficient.

## Formalization notes

- `services`, `who`, `hourlyRate` are true: categories of work, the two
  attorneys and their rates were given. `whenDone := false`: the opinion reports
  no dates. `timeSpent := false`: totals only, nothing per task. The block has no
  field separating total hours from time per task, so that choice carries the
  point the court decided; `whenDone` alone would also give the block's answer.
- Segregation between recoverable and unrecoverable claims was not decided and
  is left at the defaults.
- The court also held the contingency-fee method could not support the award
  because no money but fees was awarded; the block does not model that.

## Analysis

Both claims hold but the checker marks them stale: the block's heading sections
FA § 161.001 and CPRC § 74.351 were amended after 2001. Neither touches the proof
of a fee, so the flag is an artifact of the block covering several subjects.
