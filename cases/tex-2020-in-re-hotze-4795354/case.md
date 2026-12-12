# In re Hotze

- Court: Supreme Court of Texas (Hecht, C.J.)
- Docket: 20-0739
- Decided: 7 October 2020
- CourtListener cluster: 4795354
- Block: `TxLaw.Rules.EL.EarlyVotingPeriod`

## Facts (from the opinion)

The general election was set for 3 November 2020. On 27 July the Governor, by
proclamation under the Texas Disaster Act, suspended the statutory start of
early voting and began it on 13 October. Relators sought mandamus on
23 September to have the election run by the statute.

## What the court decided

Mandamus denied for the relators' unexplained delay. The court did not decide
whether the proclamation was valid. In describing what was suspended it stated
the statutory start date:

> "“early voting by personal appearance begins on
> the 17th day before election day” 5—this year, October 19."

(The "5" is the opinion's footnote mark, citing § 85.001(a).)

Results checked:

1. Under § 85.001 as written, early voting for the 3 November 2020 election
   began on 19 October.

## Formalization notes

- **What is tested is not the holding.** The holding (delay) is computed by no
  block. The claim is the court's own application of § 85.001 to this
  election's date. Justice Devine, dissenting from the denial in the companion
  No. 20-0751 (cluster 4795356), spells out the same steps: the 17th day was
  Saturday 17 October, so § 85.001(c) moves the start to 19 October.
- `Version.prior`: the text "begins on the 17th day ... through the fourth day
  before" is the one in force in 2020 (amended in 2025 by S.B. 2753).
- The block numbers days with Monday at `0 mod 7`; `dayNo` shifts the harness
  day number by 2 to give that alignment.
- No state holiday falls in the dates that matter, so `holidays := []`.
- The claim is reported *stale* because § 85.001 was amended in 2025; the
  `Version.prior` argument already selects the earlier text, but it is not a
  `Day` the checker can see.
