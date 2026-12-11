# Ex parte Stanley Lee Johnson

- Court: Texas Court of Criminal Appeals (habeas; Keller, P.J., dissenting, joined by Slaughter, J.)
- Docket: WR-95,630-01 (Harris County cause 1087344-A)
- Filed: 19 June 2024
- CourtListener cluster: 9758662

Only the dissent is in the source file; the Court granted relief (involuntary
plea under Ex parte Mable). The grades checked are the dissent's statements of
the law, which the majority did not dispute in the file we have.

## Facts (from the opinion)

Johnson was charged with possession of "4 grams or more but less than 200 grams
of PCP, with intent to deliver". In 2006 the State abandoned "intent to
deliver" in exchange for a guilty plea, and he received the two-year minimum.
In 2021 the PCP was tested at "2.518 +/- .026 grams".

## What the court said (results checked)

1. The charged offense "was a first-degree felony" (§ 481.112(d)), "with a
   punishment range of 5 to 99 years or life" (Penal Code § 12.32(a)).
2. Without intent to deliver, the offense was "a second-degree felony"
   (§ 481.115(d)).
3. At about 2.5 g, possession is "a third degree felony" (§ 481.115(c)).
4. Possession with intent to deliver 2.5 g is "a second degree felony"
   (§ 481.112(c)).

## Formalization notes

- Blocks: `HS.ControlledSubstanceDelivery` (1, 4) and
  `HS.ControlledSubstancePossession` (2, 3). PCP (phencyclidine) is taken as
  Penalty Group 1, as the dissent's citations to §§ 481.112 and 481.115 imply.
- Charged weight: 4,000 mg (bottom of the 4–200 g band). Tested: 2,518 mg (the
  ±0.026 g margin does not cross a threshold).
- Governing date: offense date not stated; plea in 2006, so 1 January 2006.

## Analysis (stale)

All five claims hold under today's text; all are stale because §§ 481.112–.117
were amended after 2006 (S.B. 1969, 2009; H.B. 1694 and S.B. 768, 2021; H.B. 6,
2023). The bands the dissent cites match today's ladders.

## Dated rules (2026-12-11)

`HS.ControlledSubstanceDelivery` now has dated rules (§ 4 of the block: versions from 1 Sept 1994, 1 Sept 2007 (H.B. 946), 1 Sept 2011 (S.B. 331) and 1 Sept 2023 (H.B. 6)). The three delivery claims use `gradeOn` and `punishedAsOn` with 1 January 2006, the `v1994` text. (c) and (d) named their degrees then as now, and § 12.32(a) gave 5 to 99 years or life, so all three hold. The two possession claims (§ 481.115) are on `HS.ControlledSubstancePossession`, which this change does not date, and stay stale.
