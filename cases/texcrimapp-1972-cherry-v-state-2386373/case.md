# Cherry v. State

- Court: Court of Criminal Appeals of Texas
- Docket: 44761
- Decided: 28 June 1972 (488 S.W.2d 744)
- CourtListener cluster: 2386373
- Block: `TxLaw.Rules.CR.AppealsArrestAndStrikes` (art. 35.16)

## Facts (from the opinion)

Cherry was convicted of the murder with malice of a deputy sheriff on 10
January 1969 and sentenced to death. Prospective jurors Musick and Sanders were
excused on the State's challenge because they said they could not consider the
minimum sentence of two years if he were found guilty of murder with malice.

## What the court held

The excusals were proper even though the State sought death:

> "the jurors were properly excused on the State"

(the sentence goes on: on its motion for cause under art. 35.16).

Results checked:

1. A juror who cannot consider the minimum punishment is challengeable by the
   State.
2. Granting that challenge is upheld.

## Formalization notes

- `stances := [.wouldNotConsiderMinimum]`: what the two jurors said.
- The dated rule `challengeableOn` answers `none` before 26 August 1991, so the
  claims use the undated `challengeable`.
- Not claimed: the twenty-two other jurors excused under art. 35.16(b)(1). The
  court held the questions put to them proper under *Witherspoon*, but the
  opinion does not recite their answers.
- Not tested: the other grounds. The refusal to charge on aggravated assault
  rests on a presumption of intent from use of a pistol, and the refusal of a
  self-defense charge on there being no evidence of it; encoding either as "no
  account in evidence" would put the holding into the facts. The death sentence
  was commuted to life before rehearing.
- Governing date: the offense, 10 January 1969.

## Stale claims

The claims are proved but marked *stale*: art. 35.16 has been amended since
(1975, 1981, 1983 and later), and the dated rule does not reach back this far.

Not legal advice.
