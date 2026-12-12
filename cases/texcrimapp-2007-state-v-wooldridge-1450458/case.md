# State v. Wooldridge

- Court: Court of Criminal Appeals of Texas
- Docket: PD-1482-05 · Decided: 31 October 2007 (237 S.W.3d 714)
- CourtListener cluster: 1450458
- Also: cluster 2938559 (slip-opinion copy of the same opinion)
- Block: `TxLaw.Rules.PE.RepeatFelonyOffenders`

## Facts (from the opinion)

Wooldridge committed aggravated assault with a deadly weapon (second degree) on
2 March 2002. The indictment alleged two prior felony thefts of property worth
at least $750 but less than $20,000, committed in 1990 and 1992, the second
after the first conviction became final. Both were third-degree felonies when
committed; under the 1994 Code the same thefts would have been state jail
felonies or Class A misdemeanors. The trial judge accepted the convictions but
ruled that the reclassification kept them from raising the minimum to 25 years,
and assessed seven years.

## What the court held

The court agreed with the court of appeals that the convictions could be used
under § 12.42(d), and held that a remand for a new punishment hearing does not
violate double jeopardy.

> "The alleged convictions were for offenses that were third degree felonies when they were committed."

> "We agree with that holding."

Results checked:

1. With the two priors, 25 to 99 years or life.
2. The seven-year sentence was below the authorized minimum.
3. Had the thefts been state jail felonies, § 12.42(d) would not apply (the
   court's account of the 1994 Code).
4. Rejected: the trial court's second-degree range.

## Formalization notes

- Governing date: the offense, 2 March 2002 (version `v1997`).
- The priors are entered with the grade they had when committed (`kind := .other`).
  The legal question the trial court got wrong, whether a later reclassification
  changes that, is not computed by any block: the block takes the prior's kind
  as given. What it computes is § 12.42(d): two previous felonies, in sequence.
- Only the years of the prior offenses are given; 1 July of each year and 180
  days to finality are placeholders that keep the alleged sequence.
- Claim 3 also drops the misdemeanor possibility: a Class A misdemeanor theft
  would not be a previous felony at all.
- The theft grading the court recites (1989 and 1994 texts) is earlier than the
  dated rules of `Theft`, so it is not checked.
- The double-jeopardy holding is not modelled.

Not legal advice.
