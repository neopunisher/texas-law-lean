# Colella v. State

- Court: Court of Criminal Appeals of Texas (en banc)
- Decided: 11 October 1995 (915 S.W.2d 834)
- CourtListener cluster: 2469568
- Block: `TxLaw.Rules.CR.AppealsArrestAndStrikes` (art. 35.16 and preservation)

## Facts (from the opinion)

Capital murder committed in September 1991.

- The State's challenges for cause were sustained against Bristol, Vermaas,
  Baughman and Esparza. Vermaas, Baughman and Esparza each stressed that they
  would never answer the second special issue so as to give a death sentence.
  Bristol seemed on the whole to say he could follow the scheme, but also that
  he could not kill another human being whatever the evidence showed.
- Defense challenges to Moreno, Reyes and Torres were denied; the defense
  struck each peremptorily. It used only ten of its fifteen strikes.

## What the court decided

Affirmed. The State's challenges were properly granted. Any error in denying
the defense challenges was not preserved and did no harm.

> "In the instant case, appellant used only ten of his fifteen allotted peremptory strikes."

Results checked:

1. The State could challenge Vermaas, Baughman and Esparza.
2. Sustaining the challenge to Bristol was not error.
3. The complaint about the three denied defense challenges was not preserved.

## Formalization notes

- Governing date: the offense, 14 September 1991; voir dire followed, so the
  dated `challengeableOn` answers.
- Vermaas, Baughman, Esparza: `stances := [.neverDeath]` (one value; their
  facts are stated together).
- Bristol: `stances := [.neverDeath]`, `vacillates := true`; the answer rests on
  deference to the trial court.
- Preservation: only the number of strikes used is stated. The other steps are
  set in the appellant's favour, so the result turns on that fact alone.
- The accomplice-witness, jury-charge and punishment-sufficiency points are not
  claimed: they would require putting the court's conclusion into the facts.
