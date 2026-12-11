# Ex parte Dotson

- Court: Court of Criminal Appeals of Texas
- Docket: WR-74,562-02 · Decided: 16 March 2022
- CourtListener cluster: 6452977 (the dissenting opinion of Slaughter, J.; the Court's
  disposition is described in it)
- Block: `TxLaw.Rules.PE.RepeatFelonyOffenders`

## Facts (from the opinion)

In 2009 Dotson was tried for possession of less than a gram of cocaine, a state jail
felony, committed in November 2008. The indictment alleged two priors under former
§ 12.42(a)(2): 1992 burglary of a building and 1998 delivery of a controlled substance.
He pleaded true and got 18 years (second-degree range). The delivery conviction "was in
fact a state-jail felony. Although punishment for that offense had been enhanced ... the
offense remained classified as a state-jail felony for future enhancement purposes. See
Campbell", so it "was unavailable to use as a 'felony' to enhance" under (a)(2).

## What the court said

The Court granted a new appeal for ineffective assistance of appellate counsel in not
challenging the improper enhancement; the dissent would deny relief (other priors could
have supported the enhancement; laches).

Claims: second-degree enhancement on these two priors improper (Court); second-degree
range (trial court — should fail).

## Formalization notes

- Governing date: November 2008 (day not given; the 1st).
- The delivery prior is `kind := .stateJail` (Campbell, as the opinion states).
  Prior dates not given; assumed.
- Former § 12.42(a)(2) is now § 12.425(b) (Acts 2011, H.B. 3384); the block reads the
  latter, which says "two felonies other than a state jail felony punishable under
  Section 12.35(a)" in terms, codifying Campbell.

## Analysis

All claims are stale: the block has no dated rules and § 12.42 was amended after the governing date (in every case at least by Acts 2025, H.B. 1422 and S.B. 1610, eff. 1 September 2025). The Court's premise holds; the trial court's second-degree range fails, as expected. The governing text was former § 12.42(a)(2) ("two felonies"), read by Campbell to exclude state jail felonies; Acts 2011, H.B. 3384 moved it to § 12.425(b) with that exclusion written in. A dated rule for 2008 would need Campbell's reading.
