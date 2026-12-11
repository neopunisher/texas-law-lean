# Ex parte Smith

- Court: Court of Criminal Appeals of Texas (per curiam)
- Docket: PD-0616-04
- Decided: 19 October 2005 (178 S.W.3d 797)
- CourtListener cluster: 1633571
- Block: `TxLaw.Rules.CR.CriminalLimitations`

## Facts (from the opinion)

Smith was alleged to have assaulted Shanna Whitley "on or about the 1st day of
June, A.D., 1998". On 30 July 1998 he was indicted for aggravated assault; a
jury convicted him of the lesser misdemeanor assault, the court of appeals
reversed, and its mandate issued 21 March 2002. The State then filed an
information in county court "at the January Term, 2003" charging misdemeanor
assault, with a tolling paragraph alleging the indictment "was pending ...
until March 21, 2002". Smith sought pretrial habeas, claiming the two-year
misdemeanor limitation had run.

## What the court decided

Defects in a tolling allegation are not cognizable in pretrial habeas; the
court of appeals (which granted relief) was reversed. On the merits of
limitations the court added:

> "Thus, this is not a case in which the statute of limitations actually had
> run and prosecution was barred."

Results checked:

1. A misdemeanor carries the two-year period running from commission.
2. The information was timely once the indictment's pendency is excluded
   (art. 12.05(b)).

## Formalization notes

- Day arithmetic: dates before 2000 cannot be written as `Day`s; every date is
  shifted by 400 years (the Gregorian cycle), which keeps all differences
  exact. The `#date` line therefore shows 1 January 2000, not 1 June 1998, and
  the amendment list starts there; the 1998 text of arts. 12.02 and 12.05 is
  the one that governed, and the two-year misdemeanor period and art.
  12.05(b) were the same then.
- `kind := .assault`, `grade := .classA` (assault causing bodily injury,
  § 22.01(b)). The opinion does not say the victim was family or a dating
  partner, so `familyOrDating := false` (12.02(b), added later, would give
  three years and only help the State).
- Presentment: "January Term, 2003" with no day; 31 January 2003, the latest
  day of the month, is used (the worst case for timeliness).
- `pendingDays`: 30 July 1998 to 21 March 2002, as the tolling paragraph
  alleged. The block takes any pending charging instrument; the
  "same conduct" gloss of *Hernandez v. State* (2004) is met here (same
  biting incident).
- The court of appeals' result (relief granted) rested on pleading
  deficiencies, not on the computation, so no claim is written for it.

## Analysis

Both claims hold but are stale: the block reads arts. 12.01–12.05 as of 2025
and the case is governed by the 1998 text; the checker lists amendments from
2000 on (it cannot show 1998–1999). The amendments to art. 12.01 add felony
categories, and the 12.02(b) family-violence assault period (three years) came
later; none changes the two-year period for this misdemeanor assault or the
art. 12.05(b) exclusion. A dated rule is not needed for this result.

**Date update (2026-12-11):** `Day` now reaches dates before 2000, so the `#date` above is the actual (or stated assumed) date, and the report lists the amendments made since it. Earlier notes saying the date was shown as 1 January 2000 no longer apply.
