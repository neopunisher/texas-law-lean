# Reed v. State

- Court: Court of Criminal Appeals of Texas
- Docket: 1410-01
- Decided: 14 May 2003 (117 S.W.3d 260)
- CourtListener cluster: 1427807
- Block: `TxLaw.Rules.PE.CulpabilityAndParties`

## Facts (from the opinion)

On 20 June 1999 Reed came from behind a fence and began shooting. Coartne
Robinson was killed; Anita Gaitlin was struck in the leg as she ran. The
indictment for aggravated assault on Gaitlin alleged that he "intentionally and
knowingly" caused bodily injury by shooting her. Over objection the charge let
the jury convict if he acted "intentionally or knowingly or recklessly", and it
did convict.

## What the court decided

The Court of Appeals held that because recklessness is included in knowledge
and intent, the charge could submit all three. The Court of Criminal Appeals
reversed and remanded for a harm analysis: the charge let the jury convict him
for recklessly disregarding the risk that a shot fired at Robinson might hit
someone else, conduct not alleged.

> "We hold that the trial court improperly broadened the indictment by including
> "recklessly" in the jury instructions when the indictment alleged
> "intentionally" and "knowingly.""

Results checked:

1. The reckless route is reckless, and neither knowing nor intentional.
2. The charge submitted a mental state that proves neither state alleged.
3. Recklessness does not prove knowledge (court of appeals' inference rejected).

## Formalization notes

- Governing date: the offense, 20 June 1999.
- `recklessShot` is the route the court says the charge opened, not a finding of
  what Reed thought. Its fields are the elements of § 6.03(c) and nothing else.
- The court of appeals' "recklessly is included in" knowingly is right in one
  direction (§ 6.02(e): proof of knowledge is proof of recklessness). The claim
  rejects the other direction, which its conclusion needed.
- Not modelled: Code of Criminal Procedure art. 21.15 (the acts relied on for
  recklessness must be alleged), the lesser included offense route by which
  recklessness can still be submitted (art. 37.09), and harm. The court's
  holding about the indictment rests partly on these; the claims test only its
  premise that a reckless finding is not a finding of what was alleged.

## Analysis

All three claims hold. The rules have no notion of a variance between charge and
indictment; they supply the ordering of mental states the holding depends on.

Not legal advice.
