# Thomas v. Oldham

- Court: Supreme Court of Texas
- Docket: D-4559, with Gibson v. Spinks, 94-0207
- Decided: 16 March 1995 (895 S.W.2d 352)
- CourtListener cluster: 2457165
- Block: `TxLaw.Rules.CP.CommonClaims` (§ 101.106, 1985 text)

## Facts (from the opinion)

*Thomas.* Howard Oldham, driving in the course and scope of his employment with
the City of Houston, rear-ended a car driven by Sharon Thomas and owned by her
mother, Alice McNeal. They sued Oldham and the City together. After a jury
verdict, judgment was rendered against both.

*Gibson.* Daniel Gibson, driving in the course and scope of his employment with
the Town of South Padre Island, ran a red light and hit a vehicle in which
Candace Spinks rode. She sued the Town and Gibson; after a bench trial,
judgment was rendered against both. Gibson raised § 101.106 in his motion for
new trial.

## What the court decided

§ 101.106 bars judgment against the employee even when it is rendered at the
same time as the judgment against the governmental unit. The Houston court of appeals,
which had reformed the judgment so that nothing was recovered from Oldham, was
affirmed on this point; the Corpus Christi court, which had allowed concurrent
judgments against Gibson, was reversed.

> "we hold that a judgment in an action against a governmental unit under the
> Tort Claims Act bars the simultaneous rendition of judgment against the
> employee"

Results checked:

1. Oldham is out.
2. Gibson is out (the contrary holding of the court of appeals rejected).
3. The bar is the employee's: the unit is not barred.

## Formalization notes

- Governing date: the filing of each suit. The opinion gives no dates; 1 June
  1990 is a stand-in. Any date before 1 September 2003 selects the 1985 text.
- `judgmentForOrAgainstUnit := true`: judgment was rendered against the City and
  the Town. That the two judgments were simultaneous is not a field; the 1985
  text ("A judgment in an action or a settlement ... bars any action ...
  against the employee") has no timing condition and neither does the block.
- `sued := .bothAtOnce`. Both drivers acted in the course and scope.
- Waiver by late pleading (Gibson), open courts, and the City's evidence points
  are not modelled.

## Analysis

All four claims hold. The report marks them "stale" only because the same block
covers CPRC § 74.351 and Family Code § 161.001, amended after the governing
date; neither bears on these claims, and § 101.106 is applied by the filing
date.
