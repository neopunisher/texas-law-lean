# Carter v. State

- Court: Texas Court of Criminal Appeals
- Docket: PD-0575-19
- Decided: 31 March 2021
- CourtListener cluster: 4870714

## Facts (from the opinion)

Carter was indicted for possessing with intent to deliver "Chilly Willy",
containing fluoro-ADB, a Penalty Group 2-A substance (§ 481.1031(b)(5)), "400
grams or more". Police searched his home "some two years after the 2015
amendment". In November 2017 a jury convicted him; "sentenced to 90 years in
prison and received a $100,000 fine." The CCA held the expert testimony not
conclusory and the evidence sufficient; affirmed.

## What the court said (results checked)

1. The offense is under § 481.113 (Penalty Group 2-A, 400 g or more: (e)).
2. A 90-year sentence and a $100,000 fine (checked as within the range the
   block gives: 10 to 99 or life, fine up to $100,000).

## Formalization notes

- Block: `HS.ControlledSubstanceDelivery`. Group 2-A; weight 400,000 mg.
- Governing date: the offense date is not stated; "some two years after" the
  2015 amendment and before the November 2017 trial. 1 January 2017 is used.
- The court does not state the range itself; the claim checks only that the
  sentence imposed is inside the block's range.

## Analysis (stale)

Holds under today's text; stale only because of H.B. 6 (2023).

## Dated rules (2026-12-11)

`HS.ControlledSubstanceDelivery` now has dated rules (§ 4 of the block: versions from 1 Sept 1994, 1 Sept 2007 (H.B. 946), 1 Sept 2011 (S.B. 331) and 1 Sept 2023 (H.B. 6)). The claims use `subOn` and `punishedAsOn` with 1 January 2017, the `v2011` text. Group 2-A is within § 481.113 from S.B. 331 (1 Sept 2011). (e) carried the same range, 10 to 99 years or life and a fine up to $100,000, so both claims hold. Before H.B. 6, (e) named no degree, but no claim here asks for the degree.
