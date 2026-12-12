# Young v. State

- Court: Court of Criminal Appeals of Texas
- Docket: 62767 · Decided: 13 May 1981
- CourtListener cluster: 2375611
- Block: `TxLaw.Rules.CR.JuryChargeAndPunishment`

## Facts (from the opinion)

Conviction for aggravated robbery on 3 December 1977; life under § 12.42(d). The
indictment alleged theft without the owner's effective consent. The paragraph of
the charge applying the law to the facts listed the elements of theft but did not
require the jury to find that the appropriation was without effective consent.
The complaint was raised as an unassigned error.

## What the court held

Reversed and remanded, the State conceding that *Evans v. State* controlled. Once
the court chose to detail the elements of theft it had to require all of them:

> "court's charge was fundamentally defective, even absent objection by appellant"

Result checked: reversal without objection.

## Formalization notes

- No objection is shown (`complaint := none`); the trial day is not stated and
  1 June 1978 is assumed. It does not change the result.
- `convictsOnUnallegedTheory := false` and `lawNeverApplied := false`: the charge
  applied the law, on the indicted theory, but left out an element. Setting
  either flag to fit the result would put the holding into the facts.

## Analysis

The claim fails: `reversal` gives `some false` (affirmed). `fundamental` knows two
kinds of pre-*Almanza* fundamental error, a charge that lets the jury convict on an
unalleged theory and a charge that never applies the law to the facts. It has no
field for an application paragraph that omits an element of the offense, which is
what this court (13 May 1981, before *Almanza* in 1985) held fundamental. This is
a gap in the block's summary of case law, not a reading of statute words: art.
36.19 as quoted in the block asks only for objections at trial, and the exception
is judge-made. One could read "a theory the indictment does not allege" to cover a
conviction on less than what is alleged; on that reading the flag would be set
and the block would agree. Reported as a suspected block error; the block is not
edited.

## Update: block revised

`Review` now has `elementOmitted`, and pre-*Almanza* `fundamental` includes it (*Evans*). The formalization sets it, so the analysis above of a failing claim no longer applies.
