# Tune v. Texas Department of Public Safety

- Court: Supreme Court of Texas
- Docket: 98-0679
- Decided: 6 July 2000; rehearing overruled 24 August 2000 (23 S.W.3d 358)
- CourtListener cluster: 1992017
- Block: `TxLaw.Rules.GV.HandgunLicenseEligibility`

## Facts (from the opinion)

In 1972 Tune pled guilty to a felony (alleged theft) and was sentenced to two
years' probation. After one year and five months the district court set aside
the conviction, dismissed the indictment and discharged him. In 1996 he applied
for a concealed-handgun license. DPS denied it; the justice court and the county
court ruled for Tune; the court of appeals reversed.

## What the court decided

Tune remained "convicted" for the Handgun Act and was not eligible. The court of
appeals was affirmed.

> "remains \"convicted\" for purposes of the Handgun Act"

Results checked:

1. The set-aside conviction still fails § 411.172(a)(3).
2. Tune was not eligible for a license.
3. The county court's result, that he was eligible, was wrong.

## Formalization notes

- Governing date: the application, 1996. The day is not given; 1 June 1996
  stands in (no window in the section turns on it here).
- `setAside := true`: the order did set the conviction aside, and the field's
  docstring covers that. Whether such a set-aside removes the conviction is what
  the block, not the fact, decides.
- The 1972 theft is taken as a felony both then and at application (the
  (b-1) test); the opinion does not discuss the value taken.
- Age and every other requirement: the defaults (nothing else alleged).

## Analysis

The block gives the opposite result, and the difference is a change in the law,
so the claims are reported stale. The court applied former § 411.171(4) (the
opinion notes it was amended in 1999). Today's § 411.171(4) says "convicted"
does not include an adjudication "subsequently ... (C) otherwise vacated, set
aside, annulled, invalidated, voided, or sealed under any state or federal law".
On today's text Tune's set-aside conviction is not a conviction. The block has
no dated rule for §§ 411.171–.172; one with the pre-1999 definition is needed to
test this case.

Not legal advice.
