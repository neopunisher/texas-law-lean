# Miles v. State

- Court: Texas Court of Criminal Appeals (Keller, P.J., dissenting, joined by Hervey, J.)
- Docket: PD-1708-08 & PD-1709-08
- Filed: 7 December 2011
- CourtListener cluster: 2944120

Only the dissent is in the source file. The majority (per the dissent) found
the evidence insufficient for a Penalty Group 1 codeine offense; the dissent
would have affirmed.

## Facts (from the opinion)

Miles was indicted (caption "PG 3/4") for possession with intent to deliver
200 to 400 grams of a codeine mixture and convicted of simple possession,
enhanced by one prior felony. The jury was charged on 15 to 99 or life, the
enhanced Penalty Group 1 range.

## What the court said (results checked)

1. Penalty Group 1, 200–400 g with intent to deliver: "the maximum fine is
   $100,000" (§ 481.112(e)).
2. Possession of 200–400 g in Penalty Group 1 "is first-degree felony"
   (§ 481.115(e)).
3. Possession of 200–400 g in Penalty Group 3 "is second-degree felony"
   (§ 481.117(d)).

Not modelled: Penalty Group 4 (§ 481.118, not in the possession block's
groups; the delivery block's `possGrade` restates it), enhancement under Penal
Code § 12.42, and the sufficiency question.

## Formalization notes

- Blocks: `HS.ControlledSubstanceDelivery`, `HS.ControlledSubstancePossession`.
  Weight 200,000 mg (bottom of the band; exact weight not stated).
- Governing date: not stated; court of appeals in 2008; 1 January 2007 used.

## Analysis (stale)

All three hold under today's text; stale because of S.B. 1969 (2009), the 2021
acts and H.B. 6 (2023).

## Dated rules (2026-12-11)

`HS.ControlledSubstanceDelivery` now has dated rules (§ 4 of the block: versions from 1 Sept 1994, 1 Sept 2007 (H.B. 946), 1 Sept 2011 (S.B. 331) and 1 Sept 2023 (H.B. 6)). The delivery claim uses `punishedAsOn` with 1 January 2007, the `v1994` text. In that text (e) is "punishable by imprisonment in the institutional division ... and a fine not to exceed $100,000", so the $100,000 fine holds. The two possession claims are on `HS.ControlledSubstancePossession`, which has no dated rules, and stay stale.
