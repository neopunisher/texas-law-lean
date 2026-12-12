# Campbell v. State

- Court: Court of Criminal Appeals of Texas
- Docket: PD-0404-07
- Decided: 26 September 2007
- CourtListener cluster: 1450280
- The same opinion is in the sample again as cluster 2938729 (slip version).
- Blocks: `TxLaw.Rules.HS.ControlledSubstancePossession`,
  `TxLaw.Rules.PE.RepeatFelonyOffenders`

## Facts (from the opinion)

Campbell was charged with possession of more than one gram but less than four
grams of cocaine within 1,000 feet of an early childhood center, with two prior
felony convictions alleged for enhancement. The evidence showed less than one
gram. The trial judge, sitting without a jury, found him guilty; he pleaded true
to the enhancements and was sentenced to 35 years. The written judgment recited
the drug-free zone offense.

## What the court decided

The court of appeals held that the oral pronouncement was for simple possession,
a state jail felony, and remanded for punishment in the second degree range. The
CCA reversed and affirmed the trial court:

> "The trial judge’s comments indicate that he found the defendant guilty of a
> state jail felony, enhanced by a drug-free zone finding to a third degree
> felony, and further enhanced by two prior convictions to first-degree habitual
> status."

The opinion's statement of the law applied: more than 1 g and less than 4 g is
a third degree felony; less than 1 g is a state jail felony; simple possession
could be enhanced only to a second degree felony; in the zone, with two priors,
the range is 25 to 99 years or life.

## Formalization notes

- The decision itself is a reading of the record (which offense the judge
  pronounced). What is tested is the punishment arithmetic under each of the two
  readings the court set side by side.
- Offense date: not in the opinion. 1 January 2005 stands in; any date from
  1 September 1997 to 31 August 2007 takes the same text of § 12.42.
- § 481.134(d)(1) (drug-free zone) is not modelled by any block. The third
  degree grade of `inZone` is supplied from the opinion, so the block is not
  tested on that step. § 481.134(c)(1) (five years added to the minimum) is also
  not modelled; on the habitual range the court states 25 years.
- Priors: the opinion says "two prior felony convictions", pleaded true. They
  are taken as felonies other than § 12.35(a) state jail felonies, in the
  sequence § 12.42(d) requires. The opinion gives neither kind nor dates.
- Weights 2,000 mg and 500 mg are representative values inside the stated bands.
- The § 481.115 ladder has no dated rule, so the claims on possession grades are
  marked stale (they hold under today's text).
- Not legal advice.
