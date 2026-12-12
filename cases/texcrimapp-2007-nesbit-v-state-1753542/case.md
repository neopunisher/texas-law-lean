# Nesbit v. State

- Court: Court of Criminal Appeals of Texas
- Docket: PD-1907-05
- Decided: 13 June 2007 (227 S.W.3d 64)
- CourtListener cluster: 1753542
- Block: `TxLaw.Rules.GV.ComputationOfTime`

## Facts (from the opinion)

On 29 April 1994 the trial court adjudicated Nesbit guilty and placed him on
ten years' regular community supervision, beginning that day. The State filed
a motion to revoke on 29 April 2004. The trial court revoked; Nesbit argued the
period had expired at midnight on 28 April 2004.

## What the court decided

The motion was filed one day too late. A sentence or a term of community
supervision includes the first day on which its restrictions operate and
excludes the anniversary date. The State's reliance on Government Code
§ 311.014 did not carry the day.

> "The same day cannot be double counted."

Results checked:

1. The ten-year period expired at the end of 28 April 2004.
2. The motion of 29 April 2004 came after the period ended.

## Formalization notes

- Governing date: 29 April 1994, the day probation was imposed.
- Ten years are counted with `yearsEnd` (§ 311.005(12) with § 311.014(c)),
  the block's only rule for a period of years.
- No block models the rule the court applied (the first day of a restraint on
  liberty counts). `CR.CommunitySupervisionPeriods` has the lengths of
  community supervision but computes no expiry date; it was not used.
- The last day is a date of the period, not a filing deadline, so § 311.014(b)
  is not applied (29 April 2004 was a Thursday in any event).

## Analysis

Both results are recorded as disputed. § 311.014(c) says a number of months
counted from a day ends "on the same numerical day in the concluding month",
so the statute as the block reads it gives 29 April 2004 (the three dissenting
judges read it that way). The majority held that the duration of a restraint
includes its first day and excludes the anniversary; Presiding Judge Keller,
concurring, held that § 311.014(c) presupposes an excluded first day,
irreconcilably conflicts with the probation statute, and yields to it as the
special provision. The block is right about § 311.014 and says it does not
model other statutes or court rules with their own way of counting. It should
not be used to date the end of a sentence or of community supervision.

The block's note on `yearsCountedAsMonths_ruling` says no Court of Criminal
Appeals holding decides how years are counted under § 311.014(c). Nesbit is a
Court of Criminal Appeals holding on a period of years that the note does not
mention, though it concerns community supervision, not limitations.

The report marks these claims stale only because H.B. 229 (2025) amended
§ 311.005 by adding other definitions; § 311.005(12) and § 311.014 are unchanged.

Not legal advice.
