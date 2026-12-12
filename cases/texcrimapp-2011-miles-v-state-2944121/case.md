# Miles v. State

- Court: Court of Criminal Appeals of Texas
- Docket: PD-1709-08
- Decided: 7 December 2011
- CourtListener cluster: 2944121
- The same opinion is in the sample again as cluster 2944117 (slip version).
- Blocks: `TxLaw.Rules.HS.ControlledSubstancePossession`,
  `TxLaw.Rules.HS.ControlledSubstanceDelivery`,
  `TxLaw.Rules.PE.RepeatFelonyOffenders`

## Facts (from the opinion)

The indictment alleged that on or about 10 February 2005 Miles possessed with
intent to deliver codeine of 200 g or more but less than 400 g, and that he had
a previous felony conviction. No penalty group was alleged. The liquid weighed
304 g, with codeine at 158 mg per 100 ml and promethazine of unstated
proportion. The jury acquitted of intent to deliver and convicted of simple
possession. The punishment charge was life or 15 to 99 years and a fine of up to
$10,000; he got 21 years and $500.

## What the court decided

To measure sufficiency the court first identified the offense tried, by matching
the punishments given at trial to the statutes:

> "The charge was therefore consistent only with possession of Penalty Group 1
> codeine."

It then held the evidence insufficient for Penalty Group 1 (nothing showed the
liquid fell outside Penalty Groups 3 and 4), reversed the court of appeals,
which had affirmed on Penalty Group 4, and rendered an acquittal.

Results checked:

1. The grade of each codeine offense at 200 to 400 g.
2. The first and second degree ranges and their enhancement by one prior felony.
3. Which possession offense fits the punishment charge.

## Formalization notes

- Governing date: the offense, 10 February 2005. The delivery block and § 12.42
  are read as of that date; the possession ladders have no dated rule, so claims
  on them read today's text.
- The acquittal itself turns on penalty group membership (§§ 481.102(3)(A),
  481.104(a)(4), 481.105(1)), which no block computes: the group is an input.
  It is not tested.
- The prior is taken as a felony other than a § 12.35(a) state jail felony
  (needed for the 15 year minimum); its date is a placeholder that no claim uses
  beyond being before the offense.
- The comparison in "consistent only with possession of Penalty Group 1" is
  among the possession offenses (the jury had acquitted of delivery). Delivery
  of Penalty Group 3 or 4 codeine with the same prior also gives life or 15 to
  99 years and $10,000, so the charge alone does not exclude it; the acquittal
  does.
- Penalty Group 4 possession is taken from the delivery block's `possGrade`,
  which restates § 481.118 for comparison.
- One sentence early in the opinion says possession of "200 grams" of Penalty
  Group 1 codeine "was a felony of the second degree", citing § 481.115(d).
  Subsection (d) stops short of 200 g and (e) starts there; the opinion's own
  list of offenses later says first degree. It reads as a slip and is not
  claimed.
- Not legal advice.
