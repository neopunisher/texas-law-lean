# McGinnis v. State

- Court: Court of Criminal Appeals of Texas (en banc)
- Docket: 429-86
- Decided: 9 March 1988 (746 S.W.2d 479)
- CourtListener cluster: 1521421
- Block: `TxLaw.Rules.Theft`

## Facts (from the opinion)

Convicted by a jury of third degree felony theft under former § 31.03(d)(4)(C):
twelve pairs of jeans worth at least $200 but less than $750, taken on or about
18 October 1984, after two alleged prior misdemeanor theft convictions. The
State's own exhibit showed that the information behind the 1977 prior (cause
F 77-4136-L) was blank in its essential parts. A prior burglary was pleaded for
enhancement under § 12.42(a); the court assessed ten years.

## What the court held

The void prior could not be counted, so the felony fails; the misdemeanor charge
stands and goes to a misdemeanor court. The court of appeals' reversal is
affirmed as reformed (its dismissal of the indictment was wrong).

> "The case is simply one of the State's failure to sustain its burden of proof."

Results checked:

1. With two priors the theft was a third degree felony (the statute as quoted).
2. With the 1977 conviction out, it is a misdemeanor only.
3. The felony conviction is rejected.

## Formalization notes

- Governing date: the offense, 18 October 1984.
- Value: the lower figure, $200, is used; $749.99 is checked too.
- `priorTheftConvictions := 1` after the void conviction is removed. That the
  1977 information was blank, and so the conviction unusable, is the court's
  determination about the prior; the block does not test a prior's validity.
  What the block is asked is the grade on the priors that remain.
- The burglary enhancement under § 12.42(a) falls with the felony and is not
  formalized.
- Not legal advice.

## Analysis

The misdemeanor result holds and the rejected felony stays rejected under
today's text. "Third degree" fails and is stale: the theft block has no text
before 1 September 2011, and today's § 31.03(e)(4)(D) makes a theft with two
prior theft convictions a state jail felony. It is not a finding about the block.
