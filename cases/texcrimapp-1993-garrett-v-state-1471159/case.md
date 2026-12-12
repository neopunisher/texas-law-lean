# Garrett v. State

- Court: Court of Criminal Appeals of Texas (en banc)
- Decided: 13 January 1993 (851 S.W.2d 853)
- CourtListener cluster: 1471159
- Block: `TxLaw.Rules.CR.AppealsArrestAndStrikes` (art. 35.16)

## Facts (from the opinion)

Capital murder, June 1983. Venireman Bradley had no scruples against the death
penalty and said he could answer the special issues yes if convinced beyond a
reasonable doubt, but that the facts of the capital offense alone would never
be enough for him to find future dangerousness. The State's challenge for cause
was granted over objection.

## What the court decided

Reversed and remanded. Bradley was not challengeable; *Marras* is overruled to
the extent it conflicts.

> "we hold that a venireman is not subject to challenge for cause merely because he indicates he would require more evidence than the legal minimum in order to answer special issue two affirmatively."

Results checked:

1. The State had no challenge for cause against Bradley.
2. Granting it was error.
3. Rejected: that requiring more than the facts of the offense is a bias the
   State may challenge (*Marras*, the trial court).

## Formalization notes

- Governing date: the offense, June 1983; the voir dire date is not given.
- Claims use the undated rules (`challengeableOn` answers `none` before
  26 August 1991), so the checker marks them stale.
- Bradley: `stances := [.wantsMoreProofOfDangerousness]`.
- The block's docstring for that stance cites this case, so agreement is not an
  independent test of the block's reading.
- That the error is reversible notwithstanding unused peremptories
  (*Grijalva*) and the sufficiency points are not modelled.
