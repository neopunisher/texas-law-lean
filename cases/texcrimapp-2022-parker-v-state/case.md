# Parker v. State

- Court: Texas Court of Criminal Appeals
- Docket: PD-0388-21
- Decided: 27 July 2022
- CourtListener cluster: 7852627

## Facts (from the opinion)

Parker was charged with possession with intent to deliver "four hundred grams
or more" of psilocybin (§ 481.113(a), (e)); the packages were shipped from
Oregon and searched on delivery around 9 June 2017 under an anticipatory
warrant. He pleaded guilty "for the reduced charge of possession between one
and four grams of psilocybin" (citing § 481.113(c)) and got ten years'
deferred adjudication. The CCA held article 18.01(b) permits anticipatory
warrants.

## What the court said (results checked)

1. The charge, 400 g or more, is under § 481.113(e).
2. The reduced charge, 1 to 4 grams, is under § 481.113(c).

The holding (anticipatory warrants) is not modelled.

## Formalization notes

- Block: `HS.ControlledSubstanceDelivery`. Psilocybin is Penalty Group 2
  (§ 481.103). Weights: 400,000 mg and 1,000 mg (bottoms of the bands).
- The opinion calls the reduced charge "possession" but cites § 481.113(c),
  the delivery ladder; the check follows the citation. Under § 481.116 (simple
  possession) 1–4 g would be a third degree felony instead of second.
- Governing date: 9 June 2017, the expected delivery date in the warrant.

## Analysis (stale)

Both claims hold under today's text; stale only because of H.B. 6 (2023).

## Dated rules (2026-12-11)

`HS.ControlledSubstanceDelivery` now has dated rules (§ 4 of the block: versions from 1 Sept 1994, 1 Sept 2007 (H.B. 946), 1 Sept 2011 (S.B. 331) and 1 Sept 2023 (H.B. 6)). The claims use `subOn` with 9 June 2017, the `v2011` text. The bands (e) and (c) of § 481.113 are unchanged, so both claims hold.
