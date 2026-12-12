# Rogers v. State

- Court: Court of Criminal Appeals of Texas (en banc)
- Docket: 69598
- Decided: 3 May 1989
- CourtListener cluster: 2405635
- Block: `TxLaw.Rules.CR.AppealsArrestAndStrikes` (art. 35.16)

## Facts (from the opinion)

Capital murder of a peace officer, September 1985. The State's challenges for
cause were sustained against:

- Casey, who said under no circumstances could she return a verdict that had the
  effect of assessing death.
- Haskin, who said service would be very difficult because of her children's
  needs while her husband was away, and that her attention might wander late in
  the afternoon.
- Scott, who consistently said she could not assess as little as five years for
  murder.

## What the court decided

Affirmed. All three were properly excused. Art. 35.16 does not name hardship,
but under *Nichols* a challenge may rest on unlisted facts showing the juror
unfit.

> "Therefore, the testimony of Haskin was sufficient to support a finding by the trial judge that she was “unfit” for jury service."

Results checked:

1. The State could challenge Casey.
2. No ground listed in art. 35.16 reached Haskin (the court: appellant "is
   quite right" on that).
3. Her preoccupation was nevertheless cause on the day of the ruling.
4. The State could challenge Scott.

## Formalization notes

- Governing date: the offense, 21 September 1985 (voir dire followed; the date
  is not given). Any date before 6 May 1992 gives the same result for Haskin.
- Haskin: `preoccupied := true`. `challengeableOn` answers `none` for this date,
  so the claim uses `otherUnfitnessIsCause`, and the listed grounds are checked
  with the undated `challengeable`.
- Casey: `stances := [.neverDeath]`. Scott: `stances :=
  [.wouldNotConsiderMinimum]`.
- Not claimed: Griffin and Ross (answers that they might be impaired by
  opposition to death, upheld by deference) and the denied defense challenge to
  Alston (whether he would hold the State to its burden was the question
  decided; encoding his answers would put the conclusion into the facts).
- The other points (indictment, extraneous offenses, search, argument) are not
  about a section this block computes.
