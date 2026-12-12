# Warren v. State

- Court: Court of Criminal Appeals of Texas (on petition for discretionary review)
- Decided: 22 March 1989
- CourtListener cluster: 1784392
- Block: `TxLaw.Rules.CR.AppealsArrestAndStrikes` (art. 35.16)

## Facts (from the opinion)

Trial for aggravated robbery. The trial judge, with no challenge from either
side and over the defendant's objection, excused:

- Chapman, who said that because of an earlier jury experience he could not
  find someone guilty on the testimony of one witness without more evidence.
- Egleston, who said she did not believe she could assess a life sentence for a
  robbery without bodily injury, whatever the facts.

## What the court decided

Judgment of the court of appeals affirmed. The excusals were error because
neither juror was absolutely disqualified, but both were subject to challenge
for cause, and the error was not preserved.

> "Because neither juror Chapman nor juror Egleston fit into one of the above categories the sua sponte excusal of these jurors by the trial judge was clearly error."

Results checked:

1. Neither juror was absolutely disqualified.
2. Each was subject to a challenge for cause.

## Formalization notes

- Governing date: the trial. The date is not given; the first appeal was
  docketed in 1983, so 31 December 1982 is used.
- Chapman: `stances := [.neverConvictOnKindOfEvidence]` (a single
  eyewitness's testimony, believed beyond a reasonable doubt, is evidence the
  law allows to convict on).
- Egleston: `stances := [.wouldNotConsiderMaximum]`, `vacillates := false` (her
  last answer was that she could not).
- The court says both jurors were challengeable for bias for or against the
  defendant or against a phase of the law on which the State relies, without
  assigning each a ground.
- Preservation of error from a sua sponte excusal (the *Green* steps) is not
  claimed: the block's `preserved` is stated for a denied challenge.
