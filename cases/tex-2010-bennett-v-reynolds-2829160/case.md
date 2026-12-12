# Bennett v. Reynolds

- Court: Supreme Court of Texas
- Docket: 08-0074
- Decided: 25 June 2010 (315 S.W.3d 867)
- CourtListener cluster: 2829160
- Blocks: `TxLaw.Rules.CP.ExemplaryDamagesCap`, `TxLaw.Rules.Theft`

## Facts (from the opinion)

In 2000 Bennett, president of the James B. Bonham Corporation, had ranch hands
round up and sell thirteen head of Reynolds's cattle that had strayed onto the
Corporation's land. The sale netted $5,327.11. Reynolds sued for conversion in
2002. A criminal jury acquitted Bennett. The civil jury found conversion,
malice and theft of ten or more head of cattle in a single transaction worth
less than $100,000, assessed $5,327.11 actual damages, and $250,000 exemplary
damages against Bennett and $1,000,000 against the Corporation. Bennett
conceded he knew the cattle were Reynolds's.

## What the court decided

The theft was a third-degree felony, so the statutory cap does not apply; the
awards were nonetheless unconstitutionally excessive (due process) and were
sent back for remittitur.

> "However, the Legislature makes this statutory ceiling inapplicable to
> conduct constituting third-degree (and higher) felony theft, like stealing
> cattle."

Results checked:

1. Stealing the cattle is a third-degree felony.
2. § 41.008 does not limit the exemplary damages against either defendant.
3. In an ordinary case on these damages the cap would be $200,000.

## Formalization notes

- Governing date: the sale of the cattle, in 2000 (no exact day; 1 September
  2000 stands in).
- The grade comes from `Theft.grade` (§ 31.03(e)(5)(A), cattle in a single
  transaction), not from the opinion. The dated theft rules begin on
  1 September 2011, so the current text is read. The 2000 text of (e)(5)(A)
  asked for ten or more head and a value under $100,000; thirteen head at
  $5,327.11 meets both, so the result is the same.
- Without the cattle provision, $5,327.11 would be a state jail felony and
  (c)(13) would not lift the cap; the fifth claim (not a holding) shows the result turns on it.
- `mental := .intentional`: the jury found malice as a specific intent, and
  Bennett's knowledge was conceded.
- The Corporation's liability for Bennett's act (§ 41.005(c)) and the due
  process limit are not modelled. The remittitur is therefore not tested.

Not legal advice.

## Analysis

All claims hold under today's text and are reported stale: § 31.03 and
§ 41.008 have been amended since 2000. The checker also reports that § 31.03(e)
read literally gives both a state jail felony (by value) and a third-degree
felony (cattle); `grade` takes the higher, as the Court did.
