# Jordan v. State

- Court: Court of Criminal Appeals of Texas (en banc), direct appeal
- Decided: 23 June 1982 (635 S.W.2d 522)
- CourtListener cluster: 2409847
- Block: `TxLaw.Rules.CR.AppealsArrestAndStrikes` (art. 35.16)

## Facts (from the opinion)

Capital murder, death sentence (offense 14 October 1977). Venire member Adkins
could not consider the five-year minimum for the lesser included offense of
murder. The defense challenged him for cause; the challenge was denied. The
defense then struck him peremptorily, used all its strikes, asked for another
and was refused, and would have used it on an objectionable juror who sat.

## What the court held

The State argued the punishment range for murder was irrelevant because the
charge was capital murder. The court rejected that: denying the challenge was
reversible error. Reversed and remanded.

> "It was therefore reversible error to deny appellant's challenge for cause made against Adkins."

## Formalization notes

- The juror's stance is `wouldNotConsiderMinimum`; `stateSeeksDeath := true`
  from the death sentence.
- Governing date: the opinion gives no trial date; the offense day is used.
  `challengeableOn` answers only for rulings from 26 August 1991, so the claims
  use the current rules and are expected to be reported stale.
- The habeas-corpus block does not bear on this direct appeal. The concurrence's
  other ground (punishment-phase evidence) is not formalized.

## Analysis

The block gives the court's result on the current text. All three claims are
reported stale (art. 35.16 was amended after 1977), not as findings.
