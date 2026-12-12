# Ex parte Rodgers

- Court: Court of Criminal Appeals of Texas
- Docket: WR-89,477-01
- Decided: 8 April 2020
- CourtListener cluster: 4743406
- Blocks: `TxLaw.Rules.PE.DwiGrading`, `TxLaw.Rules.PE.RepeatFelonyOffenders`

Cluster 4743405 is the concurrence (Walker, J.) in the same case.

## Facts (from the opinion)

Rodgers was indicted for a DWI of 9 March 2017. Two prior DWI convictions of
10 November 1999 were alleged to make it a felony, but the second
(F-9652378-HW) did not exist: it repeated the first (F-9652378-IW). Two felony
DWI convictions (9 July 2008 and 5 April 2013) were alleged to enhance
punishment. Under a plea bargain the State dropped one of those, and Rodgers
was sentenced as a second-degree felon to 15 years. The habeas court found
that another conviction of 10 November 1999 (F-9949146-HW) could have been
used in place of the non-existent one.

## What the court held

Relief denied. The harm analysis of *Ex parte Parrott* applies to an invalid
jurisdictional enhancement, and Rodgers showed no harm:

> "a straightforward Parrott harm analysis demonstrates that Applicant’s
> punishment range would have been properly enhance-able from that of a
> third-degree felony to that of a second-degree felony."

Footnote 10 adds that at least three prior convictions were needed to justify a
second-degree sentence.

Results checked:

1. With the substitute conviction, third-degree DWI under § 49.09(b)(2).
2. With one further felony, second-degree punishment under § 12.42(a).
3. 15 years is within that range.
4. Two convictions, one spent on § 12.42, leave only Class A (§ 49.09(g)).
5. Rejected: misdemeanor only.

Not modelled: the harm standard itself, waiver of the indictment defect under
art. 1.14(b), subject-matter jurisdiction, and whether the alternative
convictions were linked to Rodgers.

## Formalization notes

- Governing date: the offense, 9 March 2017, for both blocks.
- `priorOther := 2` counts F-9652378-IW and F-9949146-HW. That F-9949146-HW
  exists and is Rodgers's is the habeas court's finding of fact, which the CCA
  accepted; the non-existent F-9652378-HW is left out.
- § 12.42(a) needs only one previous felony, so only the 2008 conviction is
  listed. Its offense date is not given; the conviction date stands in.
- The court did not decide whether Rodgers was estopped, nor whether a
  punishment allegation can double as a jurisdictional one (the concurrence's
  point). Neither is claimed.
