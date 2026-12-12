# Williams v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 11 July 1984
- CourtListener cluster: 2451650
- Block: `TxLaw.Rules.CR.PleasAndWaivers`

## Facts (from the opinion)

Appellant was indicted for capital murder (killing a store clerk during a
robbery on 13 October 1980). The State sought death. He pleaded guilty before
a jury; the State put on evidence, the jury returned an instructed verdict of
guilty, answered the punishment issues and death was assessed. The record holds
no written waiver of a jury. He argued that a guilty plea to a jury in a capital
case is in effect a forbidden jury waiver.

## What the court decided

Affirmed. A plea of guilty before a jury is a trial by jury, not a waiver of
one; no written waiver was needed; and (footnote 3) no evidence need be entered
on a guilty plea before a jury, only on one before the court.

> "we hold that a plea of guilty before a jury in a capital case constitutes trial by jury."

## Formalization notes

- Governing date: the offense, 13 October 1980. The opinion does not give the
  day of the plea; any day from June 1973 to September 1991 gives the same
  results.
- `charge := .capitalDeathSought`: the sentence was death, assessed on the
  State's case.
- `beforeJury := true` is the observable fact that the plea was taken to a jury,
  not the court's legal conclusion that this is no waiver. The waiver fields are
  all `false` (there was no waiver of any kind).
- The elements list only labels the offense; with a jury verdict art. 1.15 asks
  for no evidence, so the empty evidence list is deliberate (the point of
  footnote 3), not the record's state (the State did put on evidence).
- Not formalized: the range admonishment (the court held art. 26.13 was
  "complied fully" with; the range "life or death" does not fit `RangeTold`'s
  years, and entering `delivery := .correct` would assume the answer), the
  self-incrimination warning (no `Admonition` for it), and the capital
  punishment issues.
