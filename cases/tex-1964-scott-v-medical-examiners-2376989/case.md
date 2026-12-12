# Scott v. Texas State Board of Medical Examiners

- Court: Supreme Court of Texas
- Docket: A-10105 (384 S.W.2d 686)
- Decided: 11 November 1964
- CourtListener cluster: 2376989
- Block: `TxLaw.Rules.CN.BillOfRightsAndProperty`

## Facts (from the opinion)

On 18 August 1962 the Board of Medical Examiners revoked Dr. Scott's license
under art. 4505(4) for prescribing narcotics to known addicts. Art. 4506 gave
an appeal to district court by trial de novo, as from justice court to county
court. The district court tried the case to a jury with the burden on the
Board, then entered judgment notwithstanding the verdict for Scott. The court
of civil appeals held the trial de novo provision violated art. II § 1 and
remanded for review under the substantial evidence rule.

## What the court decided

Reversed the court of civil appeals and affirmed the district court. Revoking
one practitioner's license is not policy making; a judge or jury may decide the
facts anew.

> "we sustain the constitutionality of the de novo appeal requirement"

Results checked:

1. The trial de novo requirement of art. 4506 does not violate art. II § 1.
2. The court of civil appeals' contrary holding is rejected.

## Formalization notes

- Governing date: the appeal from the Board's 1962 order. Art. II § 1 has not
  changed since 1876.
- The measure is `Measure.deNovoReviewOfAgencyDecision` with
  `policyMaking := false`: revoking one practitioner's license under the
  Legislature's standards concerns only that person.
- Griffin, J., dissented; Smith, J., concurred.

## Analysis

Both claims hold. Art. II § 1 bars a department from exercising a power
"properly attached to either of the others", so a trial de novo offends it only
where the agency's act is itself such a power: one that "involves public policy
or is policy-making in effect". *Gerst v. Nixon*, 411 S.W.2d 350 (Tex. 1966),
a finding on public need for a new savings association, is on that side of the
line. `policyMaking` is the input that separates the two.

Not legal advice.
