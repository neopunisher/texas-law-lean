# Fullbright v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 6 November 1991
- CourtListener cluster: 2443086
- Block: `TxLaw.Rules.PE.RepeatFelonyOffenders`

## Facts (from the opinion)

Two aggravated robbery indictments (1988), each alleging two prior felonies
under § 12.42(d): a 1975 burglary of a habitation (probation, revoked 13 October
1975, ten years) and a 1985 aggravated assault with a deadly weapon (probation,
revoked 1986). Fullbright pleaded true to the burglary and not true to the
assault, whose probation the law did not allow (art. 42.12, § 3g(a)(2)). The
jury found both and assessed 75 years. The court of appeals held he could not
attack the void judgment after accepting its leniency.

## What the court held

Reversed for a new punishment hearing: the void conviction should not have been
used, and the error was not harmless.

> "Such a finding increased the minimum punishment for the offense of aggravated robbery from 15 years to 25 years."

Results checked:

1. Without the void conviction: life, or 15 to 99 years (§ 12.42(c)).
2. With it, as charged to the jury: life, or 25 to 99 years (§ 12.42(d)).
3. The second prior offense came after the first conviction was final, so (d)
   would otherwise have been open.

## Formalization notes

- Governing date: the offense is in 1988 (no day given); 1 January 1988 entered.
- Aggravated robbery is first degree (§ 29.03(b)).
- That the assault judgment is void, so is no previous conviction, is the court's
  holding on art. 42.12 § 3g. No block computes it (`CR.CommunitySupervisionPeriods`
  has not the § 3g bar), so it is applied by leaving that prior out of the first
  fact value. What is tested is the range each record gives, the basis of the
  harm holding.
- Burglary: offense taken as 1 July 1975, final on revocation, 13 October 1975.
  Aggravated assault offense taken as 1 January 1985.
- The claims read today's § 12.42 (stale); the two ranges are unchanged since 1983.
