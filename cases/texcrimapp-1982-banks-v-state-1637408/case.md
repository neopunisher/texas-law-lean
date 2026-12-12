# Banks v. State

- Court: Court of Criminal Appeals of Texas (en banc)
- Docket: 68933
- Decided: 3 November 1982 (643 S.W.2d 129)
- CourtListener cluster: 1637408
- Block: `TxLaw.Rules.CR.AppealsArrestAndStrikes` (art. 35.16)

## Facts (from the opinion)

Capital murder committed in April 1980. Two prospective jurors were excused for
cause.

- Swanger agreed that she would automatically vote against the death penalty
  whatever the facts, then answered "No" to a question whether no set of facts
  would change her opinion.
- Rogers said she would automatically vote against the death penalty whatever
  the facts of the case might be. (The dissent says she later insisted she
  would follow the judge's instructions.)

## What the court decided

Affirmed. Both were properly excused.

> "Both prospective jurors were properly excused."

Results checked:

1. The State could challenge Swanger for cause.
2. The State could challenge Rogers for cause.

## Formalization notes

- Governing date: the offense (April 1980); the voir dire date is not given and
  is later.
- Claims use the undated `challengeable` (`challengeableOn` answers `none`
  before 26 August 1991), so the checker marks them stale.
- Both: `stances := [.neverDeath]`, taken from the answers the majority quotes.
  Swanger's last answer could be read the other way; a venireperson who
  vacillates would be a deference case (`vacillates`), which the majority does
  not say.
- The majority does not name the subsection; the dissent presumes (b)(3).
