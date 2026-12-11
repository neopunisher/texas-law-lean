# Ex parte Martin Pena

- Court: Texas Court of Criminal Appeals (habeas; Richardson, J., dissenting, joined by Alcala and Walker, JJ.)
- Docket: WR-84,073-01 (Harris County cause 1379020-A)
- Filed: 15 November 2017
- CourtListener cluster: 4444727

The Court denied relief; the file holds the dissent, which states the facts
and the grade.

## Facts (from the opinion)

On 27 February 2013 officers stopped Pena's car; an inventory search found 26
wrapped packages that field-tested positive for cocaine. He pleaded guilty to
possessing with intent to deliver cocaine "weighing at least 400 grams by
aggregate weight", and "was sentenced to the statutory minimum term of 15
years". The arresting officer was later convicted for a drug-swapping scheme.

## What the court said (results checked)

1. "the first degree felony of manufacturing/delivering cocaine over 400 grams"
   (§ 481.112(f)).
2. 15 years is "the statutory minimum".

## Formalization notes

- Block: `HS.ControlledSubstanceDelivery`. Weight 400,000 mg (the bottom of the
  band pleaded).
- Governing date: the arrest, 27 February 2013.
- Not modelled: the voluntariness question.

## Analysis (stale)

Both claims hold under today's text; stale only because of H.B. 6 (2023).

## Dated rules (2026-12-11)

`HS.ControlledSubstanceDelivery` now has dated rules (§ 4 of the block: versions from 1 Sept 1994, 1 Sept 2007 (H.B. 946), 1 Sept 2011 (S.B. 331) and 1 Sept 2023 (H.B. 6)). With 27 February 2013 (the `v2011` text), the minimum-term claim holds (15 years, `punishedAsOn`). **Finding:** the grade claim fails. Before H.B. 6 (eff. 1 Sept 2023) § 481.112(f) read "is punishable by imprisonment ... for life or for a term of not more than 99 years or less than 15 years" and named no degree. H.B. 6 § 4 added "a felony of the first degree". So `gradeOn` gives `some none`, not `some (some .first)`; the band (`subOn` = (f)) and the range are right. The dissent's "first degree felony" is the usual way of calling it, but the 2013 text did not say so. The block records this as the open question `CaseLaw.degreeBeforeHB6`.
