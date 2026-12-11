# Jordan v. State

- Court: Texas Court of Criminal Appeals
- Docket: PD-973-06
- Decided: 18 June 2008 (256 S.W.3d 286)
- CourtListener cluster: 2344470

## Facts (from the opinion)

Jordan was indicted for "possession of 988.76 grams of cocaine with intent to
deliver" (§ 481.112(f)), with two prior Oklahoma possession convictions alleged
for enhancement under Penal Code § 12.42(d). He pleaded guilty; the jury found
both enhancements true and assessed life. The court of appeals found the
evidence insufficient on the sequence of the priors and remanded for a new
punishment hearing; the CCA affirmed (no harm analysis).

## What the court said (results checked)

1. The offense is under § 481.112(f) (footnote 3).
2. Without the second enhancement, "the applicable range of imprisonment would
   have been life or anywhere between fifteen years and ninety-nine years"
   (citing § 481.112(f)).

The holding itself (no harm analysis for an unproven § 12.42(d) sequence) is
about Penal Code § 12.42, not modelled.

## Formalization notes

- Block: `HS.ControlledSubstanceDelivery`. Cocaine is Penalty Group 1; conduct
  possession with intent to deliver; weight 988,760 mg; no child present.
- Governing date: the offense date is not in the opinion. The first appeal was
  docketed in 2001 (No. 2-01-530-CR), so the offense was in or before 2001;
  1 January 2001 is used.
- Enhancement under Penal Code § 12.42(d) (25 to 99 or life) is not modelled.

## Analysis (stale)

Both claims hold under today's text but are stale: §§ 481.112–.114 were amended
after the governing date (2001 act eff. 1 Sept 2001; S.B. 1969, 2009; H.B. 6,
2023) and the block has no dated rules. The opinion's own statement of the
(f) range (15 to 99 or life) matches today's (f), so the bands relevant here
appear unchanged; a dated rule would confirm it.

## Dated rules (2026-12-11)

`HS.ControlledSubstanceDelivery` now has dated rules (§ 4 of the block: versions from 1 Sept 1994, 1 Sept 2007 (H.B. 946), 1 Sept 2011 (S.B. 331) and 1 Sept 2023 (H.B. 6)). The claims use `subOn` and `punishedAsOn` with 1 January 2001, the `v1994` text. H.B. 3351 (eff. 1 Sept 2001) amended only (a) of each section, so the date's uncertainty around 2001 does not matter. Both claims hold: (f), 15 to 99 years or life. Once the catalog is rebuilt they are no longer stale.
