# State v. Turner

- Court: Court of Criminal Appeals of Texas (en banc)
- Docket: 174-94
- Decided: 10 May 1995 (898 S.W.2d 303)
- CourtListener cluster: 2432623
- Blocks: `TxLaw.Rules.CR.PleasAndWaivers`, `TxLaw.Rules.CR.CriminalLimitations`

## Facts (from the opinion)

Indicted 11 January 1993 for a theft committed about 29 August 1987. On the day
set for trial (8 March 1993, from the dissent's recital) appellee moved to
dismiss: the indictment showed on its face that limitations had run. The trial
court granted the motion; the Court of Appeals affirmed, holding limitations a
defense that may be raised on the day of trial.

## What the court decided

Reversed and remanded. A limitations bar on the face of an indictment is a
defect of substance (art. 27.08(2)); art. 1.14(b) forfeits it unless raised
before the day of trial.

> "There is more than five years between the date of the alleged offense and the date of the indictment."

## Formalization notes

- `trialDay := 8 March 1993`, the day set for trial, and `objected` the same day.
  Trial never began because the motion was granted; the majority did not decide
  when trial "commences" (footnote 4). The block's `objectedInTime` treats the
  day of trial as too late, a doctrine its docstring takes from this case, so the
  forfeiture claim checks the formalization of *Turner* against itself.
- Theft, a felony (it was in district court); the grade is not stated and
  art. 12.01's theft period does not depend on it. No absence or tolling: the
  court notes none was pleaded.
- The limitations block reads today's art. 12.01 (theft, five years, now
  (4)(A)); in 1993 the same period stood elsewhere in art. 12.01. The limitations
  claim is therefore reported stale; it holds under today's text, and the court
  says more than five years had passed.
