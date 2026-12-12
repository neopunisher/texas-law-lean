# Bradley v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 18 January 1978
- CourtListener cluster: 2439735
- Block: `TxLaw.Rules.CR.JuryChargeAndPunishment`

## Facts (from the opinion)

Indictment: on 13 February 1975 Bradley, without the owner's effective consent and
with intent to deprive, exercised control over and obtained over $10,000 in cash.
The paragraph of the charge applying the law to the facts let the jury convict if
he "unlawfully exercise[d] control over or obtain[ed]" the money with intent to
deprive, without finding the lack of effective consent. The abstract instructions
defined the terms. No objection is shown. Ten years.

## What the court held

Reversed and remanded: the charge was fundamentally defective.

> "This charge is fundamentally defective because it allowed the jury to convict appellant without finding all of the statutory elements of the offense."

Results checked:

1. Leaving an element out of the application paragraph is error without request.
2. It reverses without objection (before *Almanza*).

## Formalization notes

- No objection is shown (`complaint := none`); the trial day is not stated and
  1 July 1975 is assumed (the first appeal was dismissed in December 1975).
- `convictsOnUnallegedTheory := false` and `lawNeverApplied := false`: the charge
  applied the law, on the indicted theory, but left out an element. Setting either
  flag to fit the result would put the holding into the facts.

## Analysis

Claim 2 fails: `reversal` gives `some false`. The block's `fundamental` knows two
kinds of pre-*Almanza* fundamental error (a charge on an unalleged theory, a
charge that never applies the law to the facts) and has no field for an
application paragraph that omits an element, which this court held fundamental.
Art. 36.19 asks only that the error be objected to or deny a fair trial; the
exception is judge-made, so the gap is in the block's summary of case law. Same
gap as `texcrimapp-1981-young-v-state-2375611`. The other reading (convicting on
less than was alleged is a theory the indictment does not allege) would make the
block agree. Reported as a suspected block error; the block is not edited.

Not legal advice.

## Update: block revised

`Review` now has `elementOmitted`, and pre-*Almanza* `fundamental` includes it (*Evans*). The formalization sets it, so the analysis above of a failing claim no longer applies.
