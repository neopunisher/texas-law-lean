# Ivey v. State

- Court: Court of Criminal Appeals of Texas
- Docket: PD-0552-08
- Decided: 11 February 2009 (277 S.W.3d 43)
- CourtListener cluster: 1767234
- Block: `TxLaw.Rules.CR.CommunitySupervisionPeriods`

## Facts (from the opinion)

Ivey was convicted by a jury of misdemeanor driving while intoxicated (Penal
Code § 49.04(a), (b)). He elected jury punishment and deliberately filed no
sworn motion saying he had no prior felony conviction, so the jury could not
recommend community supervision. The jury assessed 35 days in county jail and a
$2,000 fine. The trial judge nevertheless suspended the sentence and placed him
on community supervision for two years (with a 30-day jail term and other
conditions), suspending all but $500 of the fine. The information was filed in
May 2005 (dissent's recital).

## What the court held

Affirmed. A trial judge may place an eligible defendant on community
supervision under art. 42.12, § 3, even though the jury assessed punishment and
did not recommend it.

> "We hold that a trial court may place an eligible defendant on community supervision even if the defendant has elected to have his punishment assessed by the jury and the jury does not recommend it."

Results checked:

1. A defendant sentenced to county jail time and a fine is eligible for
   judge-ordered community supervision.
2. The two-year period the judge set is within the misdemeanor maximum.

## Formalization notes

- Governing date: the offense date is not given; May 2005, when the information
  was filed, stands in.
- The block models art. 42A.053 (the 2017 recodification of art. 42.12, § 3),
  not the 2005 text of art. 42.12.
- `grade := .classB`: the opinion says misdemeanor DWI under § 49.04(a), (b).
- `Sentence.other`: county jail and a fine are neither imprisonment nor § 12.35
  confinement.
- The test is narrow. The block's eligibility takes only the sentence, so a
  jury's non-recommendation cannot bar it; that agrees with the holding, but no
  field represents the jury's verdict on community supervision, and nothing here
  tests the jury-election argument (statutory right to jury punishment).
- Not modelled: the offense bars of art. 42A.054 (none reaches DWI as charged),
  the jail term and other conditions of supervision, fine suspension.
- Not legal advice.

## Analysis

Both claims hold under today's text and are reported stale: art. 42A.053 dates
from the 1 January 2017 recodification (H.B. 2299), after the offense. The
opinion describes the same two limits under former art. 42.12 (no suspension of
a prison term over ten years; a misdemeanor term of at most two years), so the
staleness does not appear to change either result.
