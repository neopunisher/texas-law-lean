# Ex parte Salas

- Court: Court of Criminal Appeals of Texas
- Decided: 4 February 1987 (724 S.W.2d 67)
- CourtListener cluster: 5242762
- Blocks: `TxLaw.Rules.CR.CriminalLimitations`, `TxLaw.Rules.PE.RepeatFelonyOffenders` (`sequenced` only)

## Facts (from the opinion)

On post-conviction habeas the applicant said no evidence showed that his second
prior felony was committed after his first prior felony conviction became
final (Penal Code § 12.42(d)). The first (Karnes County cause 4317) became
final on 15 January 1971. The later ones were indicted on 6 May 1975: cause
4604, aggravated assault (alleged 27 April 1975); cause 4605, attempted murder
(alleged 3 November 1974); cause 4606, carrying a handgun on licensed premises
(alleged 3 November 1974). Indictments are not evidence of the offense date,
but a final conviction lets the court presume the offense was committed within
limitations before the indictment.

## What the court held

Relief denied. Aggravated assault and the handgun offense carried three years,
so each was committed after 6 May 1972, later than 15 January 1971; attempted
murder carries no limitation and proves nothing about its date.

> "The statute of limitations for aggravated assault has long been three years."

Results checked:

1. Attempted murder: no limitation (art. 12.03(a)).
2. The handgun offense: three years (the residual subdivision).
3. Aggravated assault: three years.
4. An offense committed on or before 15 January 1971 could not have been
   timely indicted on 6 May 1975 (cause 4606), while attempted murder could.
5. The sequence § 12.42(d) requires is shown.

## Formalization notes

- Governing date: the earliest alleged date of the later offenses, 3 November 1974.
- Attempted murder is `d_a` of murder. The handgun offense is `kind := .other`.
- For claim 5 the offense date of cause 4606 is not put in by hand: it is the
  earliest day from which the block's own period still reaches the indictment
  (art. 12.04 leaves out the first and last days). The first prior's offense
  date is unknown and irrelevant to `sequenced`, which reads only the day it
  became final.
- The offense on trial is not described, so `S42.d` (which needs its grade) is
  not run.

## Analysis

Claim 3 fails under today's text: aggravated assault is now named in art.
12.01(4)(I) (five years), added long after 1987, so the claim is stale rather
than a finding about the 1975 text. On the 1975 text the court's three years is
itself doubtful: art. 12.03(d) gave an aggravated offense the period of its
primary crime, misdemeanor assault (two years). *State v. Schunior* (2016) so
held, and *State v. Bennett* (2013) called the Salas statement dicta on an
unsettled point. The block has no dated version of art. 12.01 to test that.
The result does not depend on it: cause 4606 (three years) is enough. Not legal
advice.

## Block change since the analysis above (December 2026)

`periodOn` now reads the 1975 text of art. 12.01 from 1 September 1975 and gives
a third-degree aggravated assault the two years of its primary crime then. It
answers `none` for 3 November 1974, and the claims still use `periodOf`.
