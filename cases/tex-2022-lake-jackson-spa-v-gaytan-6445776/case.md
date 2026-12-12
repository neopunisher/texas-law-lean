# Lake Jackson Medical Spa, Ltd. v. Gaytan

- Court: Supreme Court of Texas
- Docket: 20-0802
- Decided: 25 February 2022
- CourtListener cluster: 6445776
- Block: `TxLaw.Rules.CP.CommonClaims` (§§ 74.001(a), 74.351, 51.014(a)(9))

## Facts (from the opinion)

Gaytan had acne and skin treatments (laser phototherapy, skin-pen needling,
microdermabrasion, chemical peel) from Gutzman, an aesthetician employed at a
medical spa that Dr. Yarish, a physician, owned and operated. She says they left
scarring and darkening. She sued the spa and Gutzman for "medical negligence",
added Yarish, and after moving past the 120-day deadline amended to plead only
ordinary negligence over "cosmetic" treatment. She swore she never saw or
consulted Yarish. She served no expert report on anyone. The trial court denied
the motion to dismiss and the court of appeals affirmed: no physician-patient
relationship, no expert needed.

## What the court decided

The amended petition may be considered, but the claims are still health care
liability claims: Gaytan was Yarish's patient, the spa (an affiliate) and
Gutzman (an employee) are health care providers, and the standards for these
treatments need expert testimony. Reversed; dismissal is required, with fees.

> "Because the plaintiff failed to timely serve an expert report, the
> Act requires that her claims be dismissed."

Results checked:

1. The claims against the physician, the spa and the aesthetician are health
   care liability claims.
2. No report served: dismissed with fees.
3. Rejected: the court of appeals' result (motion rightly denied).
4. The denial of the motion could be appealed.

## Formalization notes

- Governing date: the filing of the suit, not given; 4 January 2017 (filed),
  1 February 2017 (answer) and 1 June 2018 (decision) stand in.
- `duringPatientCare`: whether Gaytan was Yarish's patient was the contested
  point, which the court decided from the spa's ownership and her seeking the
  treatments there. The block has no rule for forming that relationship, so it
  is taken as found and result 1 does not test it. The Lean file also checks
  the court's other ground separately (`healthExpertNeeded`, on its finding
  that the standards for these treatments are outside common knowledge): that
  claim shows either ground is enough, and likewise does not test the
  finding.
- Not modelled: whether an amended petition filed after the deadline may be
  considered; affiliate status under § 74.001(a)(1).
