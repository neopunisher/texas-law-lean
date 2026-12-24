# Felder v. State

- Court: Court of Criminal Appeals of Texas (en banc)
- Decided: 14 September 1988
- CourtListener cluster: 1563012
- Block: `TxLaw.Rules.CR.AppealsArrestAndStrikes` (art. 35.16, preservation)

## Facts (from the opinion)

Capital murder committed in March 1975; retried in 1986. The defense
challenged venireman Johnson (who could not say parole would stay out of his
punishment answers, or take the juror's oath) for cause. The challenge was
overruled. The defense at once used a peremptory challenge, later exhausted
all its peremptory challenges, was refused additional ones, and was forced to
accept a juror, Feille, whom it found objectionable and so identified.

## What the court decided

Reversed. Overruling the challenge to Johnson was error under art.
35.16(c)(2), and the error was preserved. Overruling the challenge to
venireman Stamford was also error.

> "The error was preserved, and this cause must be reversed for this error alone."

Results checked:

1. The error from the denied challenge was preserved.

## Formalization notes

- Governing date: the 1986 retrial (month and day not given; 1 January 1986
  used).
- `Preservation`: clear and specific challenge (made twice, with reasons), all
  peremptories used, more requested and refused, an identified objectionable
  juror sat.
- The challengeability of Johnson and Stamford is not claimed. Johnson would
  consider parole against the court's instructions and could not take the oath;
  Stamford would answer the deliberateness special issue yes on any finding of
  intentional murder (*Lane v. State*). Both were held biased against law on
  which the defense may rely (art. 35.16(c)(2)). The block now has
  `Stance.weighsParoleAgainstInstructions` and
  `answersSpecialIssueFromGuiltAlone`, both in `Stance.againstDefenseLaw`, for
  these; no claim has been added, so `denialReverses` is not run on them.
- Sufficiency of the evidence on the second special issue is not modelled.
