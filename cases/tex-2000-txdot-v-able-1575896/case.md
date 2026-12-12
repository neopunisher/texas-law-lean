# Texas Department of Transportation v. Able

- Court: Supreme Court of Texas
- Docket: 99-0108
- Decided: 6 July 2000, rehearing overruled 16 November 2000 (35 S.W.3d 608)
- CourtListener cluster: 1575896
- Block: `TxLaw.Rules.CP.CommonClaims` (§ 101.021)

## Facts (from the opinion)

On 7 December 1993 the Ables collided head-on, in a high-occupancy-vehicle
lane of U.S. 290, with a car driven the wrong way with its lights off. Margaret
Able was killed. The plaintiffs sued TxDOT, Metro and the City of Houston,
pleading a premises defect. The jury found Metro (and the other driver)
negligent and Metro grossly negligent, found TxDOT and the City not negligent,
and found that TxDOT and Metro were engaged in a joint enterprise.

## What the court decided

Immunity is waived as to TxDOT. A premises-defect claim under § 101.021(2) does
not depend on negligence of the unit's own employees, and a joint venturer
answers for the other's negligence as a private person would.

> "liability for premises defects under section 101.021(2) does not depend on
> the actions of its employees"

Results checked:

1. A premises defect waives immunity with no finding that an employee was at
   fault (TxDOT's contrary "so caused" reading rejected).
2. Immunity is waived as to TxDOT, which the jury found not negligent, because
   of the joint enterprise with Metro.

## Formalization notes

- Governing date: the collision, 7 December 1993.
- Metro's premises facts are the jury's finding that Metro was negligent for a
  premises defect: it knew, the Ables did not, and it failed to warn or make
  safe. The elements were not reviewed on appeal. No toll or payment is stated,
  and no special defect.
- TxDOT's own facts are the jury's finding that TxDOT was not negligent:
  no knowledge charged to it, no failure to warn or make safe.
- `TortFacts` has no field for a joint enterprise or any other way one unit
  answers for another's negligence. Copying Metro's premises facts onto TxDOT
  would give the court's answer, but that imputation is the holding itself, so
  it was not done.
- Harm is Margaret Able's death.
- Not checked: the joint-enterprise elements, the exclusion of the other
  driver's statement.

## Analysis

Claim 1 holds. Claim 2 fails: a gap in the block, not an error in the court.
§ 101.021(2) asks whether "the governmental unit would, were it a private
person, be liable to the claimant according to Texas law". A private joint
venturer is liable for the other venturer's negligence, and *Able* reads those
words to reach that. `propertyRoute` looks only to the unit's own employee,
property or premises duty.

The report marks all three claims "stale" because the same block also covers
CPRC § 74.351 and Family Code § 161.001, amended after 1993. Neither bears on
these claims, so claim 2 is a real disagreement, not a stale one.

## Update (2026-12-11)

`TortFacts.jointVenturerDefect` was added: § 101.021(2) asks whether the unit
"would, were it a private person, be liable", and a private joint venturer
answers for the other venturer's negligence. The joint enterprise is the jury's
finding, so it is entered as a fact. Both claims that failed or depended on it
are now checked against that field.
