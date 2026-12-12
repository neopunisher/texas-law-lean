# Sawyers v. State

- Court: Court of Criminal Appeals of Texas (en banc)
- Decided: 29 October 1986 (724 S.W.2d 24)
- CourtListener cluster: 2434132
- Block: `TxLaw.Rules.CR.AppealsArrestAndStrikes` (art. 35.16)

## Facts (from the opinion)

Capital murder, February 1983. The State's challenges for cause were sustained
against:

- Walling, who once he understood the procedure said he would answer a special
  issue no, whatever the evidence, so that no death sentence would follow.
- Plummer, so opposed to the death penalty that in no situation would he answer
  the special issues affirmatively.
- Bowser, who would hold the State to proof beyond all doubt on the second
  special issue.
- Meadows, who after her husband's arrest said she could not fairly listen to a
  police officer's testimony and judge his credibility as anyone else's.

## What the court decided

Affirmed. All were properly excused. Bowser fell under art. 35.16(b)(3);
Meadows's bias was established as a matter of law.

> "We find no error in the trial court’s exclusion of Dr. Walling."

> "We have read the entire voir dire examination of Meadows and find that Meadows’ bias was established as a matter of law."

Results checked:

1. The State could challenge Walling for cause.
2. The State could challenge Plummer for cause.
3. The State could challenge Meadows for cause.

## Formalization notes

- Governing date: the offense, February 1983; the voir dire date is not given.
- Claims use the undated `challengeable` (`challengeableOn` answers `none`
  before 26 August 1991), so the checker marks them stale.
- Walling, Plummer: `stances := [.neverDeath]`.
- Meadows: `stances := [.fixedOnWitnessCredibility]`, from her final answers.
  The court measured it against the bias ground of art. 35.16 ((a)(9) "bias or
  prejudice in favor of or against the defendant"), following *Hernandez*.
- Bowser is not claimed: the block has no stance for a venireperson who would
  hold the State to a higher burden than proof beyond a reasonable doubt. The
  court held this a bias against a phase of the law on which the State may rely
  (art. 35.16(b)(3)). This is a gap in the block: none of
  `Stance.againstStateLaw` covers it, so `challengeable` would answer false for
  such a juror.
- Preservation of the complaint about Plummer is a question of the objection
  made and is not modelled.
