# Lehman v. State

- Court: Court of Criminal Appeals of Texas (en banc)
- Decided: 20 June 1990
- CourtListener cluster: 1618632
- Block: `TxLaw.Rules.CR.JuryChargeAndPunishment`
  (looked at `TxLaw.Rules.Theft` for the aggregation ground and dropped it)

## Facts (from the opinion)

A former Houston police officer was convicted of third degree theft, six takings
aggregated under § 31.09 to $750 to $20,000, and sentenced by the jury to two
years. The jury had the statutory parole law instruction (art. 37.07, § 4).
There was no mention of parole in voir dire or argument, no jury note asking
about it, and two years was the minimum short of probation.

## What the court held

The instruction was error:

> "our Rose holding mandates that the giving of the statutory parole law charge
> was error."

but harmless beyond a reasonable doubt, in part because appellant received the
minimum punishment. Affirmed. On the other ground, the State need not prove
every aggregated theft, only enough to reach the pleaded value range.

Results checked:

1. No parole instruction was lawfully owed at this trial.
2. The error does not reverse: minimum punishment.

## Formalization notes

- Trial and offense dates are not stated. The trial is taken as 2 January 1986
  (the court of appeals decided in 1987), the offense as 1 October 1985. Any
  trial before 7 November 1989 gives the same result.
- `minimumPunishment`: two years for a third degree felony, as the court says.
- `reversal` is the block's art. 36.19 rule that a punishment-phase error at
  minimum punishment does not reverse. The court used the Tex. R. App. P.
  81(b)(2) standard and weighed other factors too; the block computes only the
  minimum-punishment point.
- The aggregation ground is not testable: the opinion gives no amount for any of
  the thefts, and the holding is about what must be proved under the indictment.
- Not legal advice.
