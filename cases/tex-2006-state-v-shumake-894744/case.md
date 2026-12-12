# State v. Shumake

- Court: Supreme Court of Texas
- Docket: 04-0460
- Decided: 23 June 2006, rehearing denied 22 September 2006 (199 S.W.3d 279)
- CourtListener cluster: 894744
- Block: `TxLaw.Rules.CP.CommonClaims` (§§ 101.021, 101.022)

## Facts (from the opinion)

Kayla Shumake, nine, drowned while swimming and tubing in the Blanco River in
Blanco State Park, sucked by an undertow into a man-made culvert under a park
road. The Shumakes allege that three other patrons had nearly drowned there
days before, that the Parks Department had been told, and that it neither made
the culvert safer nor warned of it, which they plead as gross negligence.

## What the court decided

The recreational use statute does not give the State back its immunity for
premises defects on recreational land; it raises the standard to gross
negligence, malicious intent or bad faith. The plea to the jurisdiction was
properly denied.

> "it does not reinstate sovereign immunity but rather immunizes the state only
> to the extent of the elevated standard"

Results checked:

1. Immunity is waived on the pleaded facts (the State's contrary reading
   rejected).
2. Without gross negligence, malice or bad faith there is no waiver.

## Formalization notes

- Governing date: the drowning. The opinion gives no date; 1 July 2001 is a
  stand-in. Neither section is applied by date in the block.
- On a plea to the jurisdiction the pleadings are taken as true:
  `unitActuallyKnew` (the reported near-drownings), `grossNegligenceOrMalice`
  (pleaded), `claimantKnew := false` (a concealed culvert, pleaded). These are
  allegations, not findings.
- `recreationalUse := true`: a park visit to swim and tube.
- No entry fee is stated, so `paidForUse := false`; it would not change the
  result while gross negligence is pleaded.
- Special defect: pleaded in the alternative, not decided; left `false`.
- Not checked: whether the culvert is a natural or artificial condition.

## Analysis

All three claims hold. The report marks them "stale" only because the same
block covers CPRC § 74.351 and Family Code § 161.001, amended after the
governing date; neither bears on these claims.
