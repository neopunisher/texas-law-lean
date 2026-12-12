# Ex parte Arnold

- Court: Court of Criminal Appeals of Texas (Panel No. 1)
- Docket: 57609
- Decided: 13 December 1978 (574 S.W.2d 141)
- CourtListener cluster: 1569194
- Block: `TxLaw.Rules.CR.HabeasCorpus`

## Facts (from the opinion)

On 8 April 1977 Arnold pleaded guilty to felony (second-offense) driving while
intoxicated, committed 28 November 1976, and was assessed two years, probated.
No appeal. The 1972 misdemeanor conviction used to make it a felony had been
dismissed in 1974 after he completed probation. He applied for habeas corpus
under art. 11.07.

## What the court held

The trial court had jurisdiction, but could convict only of the lesser
misdemeanor. The felony judgment was set aside and the case remanded for a
misdemeanor judgment.

> "petitioner is entitled to partial relief since the court was authorized to
> convict petitioner of the lesser included offense only"

Result checked:

1. The application under art. 11.07 is one on which relief could be granted (the
   court granted it). **The block disagrees**; see below.

## Formalization notes

- Filing day in this court not given; 1 January 1978 stands in (the application
  in the trial court was filed 7 September 1977).
- `disposition := .communitySupervision` for "two years, probated";
  `inCustody := false`.
- The court's own holdings are not tested: what a dismissed probated conviction
  is worth for enhancing driving while intoxicated under the 1970s law
  (art. 6701l-2; art. 42.13) is not modelled (`PE.DwiGrading` starts in 2000),
  nor is the trial court's jurisdiction over the lesser offense.

## Analysis of the disagreement

The same as in *Ex parte Barnes* (cluster 2438758). Art. 11.07 then spoke of
"final conviction in any felony case"; a probated sentence is not a final
conviction, so the block answers `wrongArticle`. The court granted relief
without discussing it. Whether the court then regularly took art. 11.07
applications from probationers should be checked before relying on either the
block or this record of it. Not legal advice.
