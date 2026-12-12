# Rohrmoos Venture v. UTSW DVA Healthcare, LLP

- Court: Supreme Court of Texas
- Decided: 26 April 2019 (578 S.W.3d 469)
- CourtListener cluster: 4614290
- Block: `TxLaw.Rules.CP.CommonClaims` § 4 (proof of a fee, `FeeProof`)

## Facts (from the opinion)

A tenant, UTSW, ended a commercial lease and won on liability. The lease gave
the prevailing party reasonable fees. UTSW's attorney testified to 20 years'
experience, a $430 rate, 750-1,000 reasonable hours, and then that his fees were
over $800,000, giving general examples (millions of emails, over forty
depositions, a forty-page motion) without saying how much time each took. The
award was $1,025,000 and the court of appeals affirmed.

## What the court held

Termination was a proper remedy. The fee evidence was legally insufficient.

> "We conclude that Howard’s testimony is legally insufficient to support the
> attorney’s fee award."

Results checked:

1. The fee proof is insufficient.
2. (rejected) The court of appeals: sufficient.

## Formalization notes

- `services := true` (general examples), `who`, `hourlyRate` true;
  `whenDone := false` (no dates testified to), `timeSpent := false` (no time per
  task, only an overall estimate and total).
- The fees were claimed under the lease, not § 38.001; the block's proof
  standard is *Rohrmoos*'s own and applies to fee shifting generally. Whether
  UTSW was a "prevailing party" and the Davidow question are not modelled.
- This case is the source of the block's `FeeProof`, so it is a consistency
  check more than an independent test.
