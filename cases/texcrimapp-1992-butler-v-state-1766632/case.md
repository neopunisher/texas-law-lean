# Butler v. State

- Court: Court of Criminal Appeals of Texas (en banc, on petition for discretionary review)
- Decided: 6 May 1992 (830 S.W.2d 125)
- CourtListener cluster: 1766632
- Block: `TxLaw.Rules.CR.AppealsArrestAndStrikes` (art. 35.16)

## Facts (from the opinion)

Trial for robbery, 1989. Venireperson DeCarlucci told the judge she had high
anxiety about sitting for three or four days, would lose pay, and was concerned
she could not be objective. The judge excused her, over the defendant's
objection and with no challenge from either side.

## What the court decided

Affirmed. The excusal was under art. 35.03 (excuses), not a strike for cause,
and was within the judge's discretion. Art. 35.16 states every ground on which
a party may have a juror removed for cause; a personal hardship is not one.
Cases saying otherwise (*Moore*, *Nichols*) were disavowed.

> "We hold that Article 35.16 is a complete list of challenges for cause."

Results checked:

1. DeCarlucci's hardship was no ground for a challenge for cause by either side.
2. She was not absolutely disqualified.

## Formalization notes

- Governing date: the trial; the month is not given (an appeal docketed in 1989),
  13 March 1989 (the offense) used.
- `preoccupied := true`, no listed ground.
- The excusal itself (art. 35.03) is not modelled.
- The block's `otherUnfitnessIsCause` keys on the day of the ruling under
  review, so for this 1989 ruling it answers true (unlisted unfitness was
  cause), while the opinion states its complete-list reading as the meaning of
  the statute and applies it to this appeal. The court did not need to decide
  whether she could have been challenged, so this is not claimed; it is worth a
  look. The block takes this very case as its cutoff.
- Later opinions do not all treat the list as complete: *Granados v. State*,
  85 S.W.3d 217 (2002), footnote 37, citing *Mason v. State*, 905 S.W.2d 570
  (1995), says the State may still assert grounds not listed. See
  `cases/texcrimapp-2002-granados-v-state-1588783/`.
