# Regent Care of San Antonio, L.P. v. Detrick

- Court: Supreme Court of Texas (tex)
- Docket: 19-0117
- Decided: 8 May 2020
- CourtListener cluster: 10018413
- Blocks: `CP.ProportionateResponsibility` (§§ 33.012(c)(1), (d), 33.013(b)(1)),
  `CP.HealthCareLiabilityCaps` (§ 74.301)

## Facts (from the opinion)

Detrick, admitted to Regent Care's skilled nursing facility, became incontinent;
nurses did not tell his doctors; a spinal-cord compression was found late and he
was left paralysed. He and his wife sued Regent Care, two doctors and their
practices, Mobilex and Dr. Wagner; all but Regent Care settled "for a total of
$1,850,000". Regent Care elected the dollar-for-dollar credit (§ 33.012(c)).
The jury found Regent Care and each settling defendant negligent, put 55% of the
responsibility on Regent Care, and awarded economic damages of $3,000,000
(future medical), $390,000 (past medical) and $245,000 (household services), and
$10,250,000 noneconomic damages. Prejudgment interest on past damages was
$51,375. The trial court applied the credit first to prejudgment interest
($51,375), then the remaining $1,798,625 27% to economic and 73% to noneconomic
damages, leaving $3,149,371 economic and $8,937,004 noneconomic; it then capped
Regent Care's noneconomic liability at $250,000 (§ 74.301) and rendered judgment
for $3,399,371. The court of appeals affirmed on these points.

## Holding

"the trial court properly applied the settlement credit to reduce the claimant's
recovery while separately applying the damages cap to reduce the defendant's
liability." Chapter 33's proportionate limit "does not apply here because the
jury found Regent Care more than 50% responsible." Affirmed.

## Governing date

Chapter 74 applies to actions filed on or after 1 September 2003; the filing
date is not stated (court of appeals 2018). 1 January 2014 is assumed.

## Claims

1. Election of (c)(1) — holds (stale).
2. Regent Care, 55%, jointly and severally liable under § 33.013(b)(1) — holds (stale).
3. Detrick's recovery after the credit is $12,086,375 — **fails**: the block gives
   $12,035,000 (stale).
4. The $250,000 noneconomic judgment is within § 74.301 — proved.
5. The $8,937,004 left after the credit exceeds § 74.301 — proved.

## Formalization notes

- `damages` = $13,885,000, all the jury's awards (the court of appeals later
  reversed the wife's $245,000 household-services award, "not at issue here"; the
  trial court's figures include it, so it is kept).
- The settling persons are entered as one `Settling` with 45%: the jury
  apportioned only 55% to Regent Care; individual shares are not reported. Only
  the dollar amount matters under (c)(1).
- `claimant := 0`: no percentage for Detrick is reported.
- § 74.301: the court quotes (a) but the trial court cites (b) (a single health
  care institution); the block's `S301.b` reading covers it, entered as one
  `institutions` entry.
- Not modelled: prejudgment interest and the economic/noneconomic allocation of
  the credit (the Supreme Court expressly expressed no opinion on that allocation).

## Analysis

Claim 3 fails because of what the block does not model, not a disagreement: the
trial court, following Battaglia v. Alexander, applied $51,375 of the $1.85
million credit to prejudgment interest first, so only $1,798,625 reduced the
damages found ($13,885,000 − $1,798,625 = $12,086,375). The block subtracts the
whole settlement from the damages ($13,885,000 − $1,850,000 = $12,035,000); its
`Case` has no prejudgment-interest field. The difference is exactly $51,375.

The court's central holding — the credit reduces the claimant's recovery under
§ 33.012 and the cap separately limits the defendant's liability under § 74.301
— matches the block's structure (separate blocks for recovery and liability).
Claims 1–3 are stale only because the filing date is unknown; § 33.013 was
amended in 2021 (H.B. 375, S.B. 109) and § 33.012 last in 2005.
