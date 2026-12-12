# Ex parte Fulce

- Court: Court of Criminal Appeals of Texas
- Decided: 19 May 1999
- CourtListener cluster: 1762451
- Block: `TxLaw.Rules.CR.HabeasCorpus`

## Facts (from the opinion)

Fulce was convicted of possession of cocaine on 18 February 1994 and placed on
community supervision for two years. In July and December 1996, after the two
years had run, the trial court entered orders extending supervision, and on
22 August 1997 it revoked it and imposed two years' imprisonment. Fulce
applied under art. 11.07, saying supervision had expired before the violations.
By the time of decision he had been released on mandatory supervision.

## What the court held

The extensions were unauthorized and the revocation a nullity; relief was
granted and Fulce discharged. On confinement under § 3(c), footnote 1 says he
was still confined:

> "by the conditions of mandatory supervision and by the collateral consequences
> of a final conviction"

Results checked:

1. The application is properly under art. 11.07 (not 11.072): a revoked
   community supervision with a prison sentence.
2. He is confined for § 3(c), and the complaint may be decided on the merits.

## Formalization notes

- Governing date: the filing of the application. It is not given; it was after
  the revocation of 22 August 1997 and before 19 May 1999. 1 January 1998
  stands in.
- Disposition `.sentence` (a sentence put into effect after revocation).
  Possession of cocaine is taken to be a felony, as art. 11.07 requires.
- `inCustody := true` (mandatory supervision) and
  `collateralConsequence := true`, both as the footnote says.
- The claim of a revocation without authority is entered as
  `ground := .jurisdiction`.
- Not checked: the holding that the extensions were out of time. The court
  applied former art. 42.12 § 25(b) (offenses before 1 September 1993).
  `CR.CommunitySupervisionPeriods.timely` computes today's art. 42A.753(c),
  which allows an extension within a year after the period when a motion to
  revoke was filed before it ended, the later rule that footnote 2 of the
  opinion says does not apply here. It was looked at and left out.
