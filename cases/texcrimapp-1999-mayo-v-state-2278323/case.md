# Mayo v. State

- Court: Court of Criminal Appeals of Texas (per curiam)
- Decided: 15 September 1999
- CourtListener cluster: 2278323
- Blocks: `TxLaw.Rules.CR.AppealsArrestAndStrikes` (art. 35.16),
  `TxLaw.Rules.GV.JuryServiceQualificationsAndPay` (§ 62.102)

## Facts (from the opinion)

A Tarrant County jury convicted appellant of aggravated sexual assault and
indecency with a child. At the hearing on his motion for new trial he presented
evidence that one juror did not live in Tarrant County. No challenge had been
made to that juror.

## What the court decided

The court of appeals reversed: county citizenship under Gov't Code § 62.102 is
an absolute disqualification, not waived by failure to challenge. The Court of
Criminal Appeals reversed: county citizenship is part of the art. 35.16(a)(1)
qualified-voter ground, which may be waived.

> "The requirement that a juror be a county citizen is not an absolute
> requirement that cannot be waived."

Results checked:

1. The non-resident is challengeable under art. 35.16(a)(1).
2. That ground is not one of the absolute ones (so it can be waived).
3. The court of appeals' "absolute disqualification" is rejected.
4. The non-resident fails § 62.102.

## Formalization notes

- `qualifiedVoter := false` carries the court's step from county residence to
  voting qualification (Elec. Code §§ 11.001, 11.002, which no block models).
  Claims 1 and the ground claim therefore add little; the test is claims 2 and
  3, whether the block treats ground (a)(1) as waivable.
- Trial date not stated; 1 January 1996 stands in. Any day from 26 August 1991
  (where `challengeableOn` starts) gives the same result.
- The block does not model waiver by failing to challenge, or art. 44.46
  (a disqualified juror found after verdict). "Not absolutely disqualified" is
  as far as it goes.
- § 62.102: the 1999 text quoted in the opinion numbers county citizenship (2);
  the block reads today's (a)(3).

Not legal advice.
