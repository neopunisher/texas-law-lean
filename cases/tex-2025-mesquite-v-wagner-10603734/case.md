# City of Mesquite v. Wagner

- Court: Supreme Court of Texas (per curiam)
- Docket: 23-0562
- Decided: 2 May 2025
- CourtListener cluster: 10603734
- Block: `TxLaw.Rules.CP.CommonClaims` (§ 101.021)

## Facts (from the opinion)

On 29 March 2020 Officer Crawford, a Mesquite K-9 handler, was helping pursue
burglary suspects in the dark with his police dog Kozmo on a thirty-foot lead.
He shortened the lead to get past another officer handcuffing Wagner. Kozmo cut
across his path, tripping him, and bit Wagner on the shoulder. Wagner sued the
City for negligent handling of the dog, a use of tangible personal property
under § 101.021(2).

## What the court decided

Only good faith was disputed among the elements of official immunity, and the
City proved it. The officer's official immunity means the City's immunity is
not waived.

> "the governmental employer’s immunity is not waived if its employee is
> protected by official immunity"

Results checked:

1. No waiver for the dog bite.

## Formalization notes

- Governing date: the bite, 29 March 2020.
- `property := .usedByEmployee` and `employeeAtFault := true`: the plaintiff's
  pleaded case, taken at its best. The court did not reach whether the bite was
  a "use" of property, or the intentional-tort and emergency exceptions.
- `discretionaryAct` and scope were not contested; `objectiveGoodFaith := true`
  is what the court found on the officer's affidavit. That finding is not what
  is tested: the test is whether official immunity, once found, defeats the
  route under (2).

## Analysis

The claim fails, and the block looks wrong here. Its `propertyRoute` says "The
employee's official immunity does not defeat it", so `officiallyImmune` is read
only by `vehicleRoute`. § 101.021(2) waives for "personal injury and death so
caused by a condition or use of tangible personal or real property if the
governmental unit would, were it a private person, be liable to the claimant
according to Texas law". The words the block relies on ("the employee would be
personally liable") are indeed only in (1)(B), and *DeWitt v. Harris County*
(quoted in *TxDOT v. Able*, cluster 1575896) says so for premises defects,
where the unit's own duty is the basis. But a claim for an employee's use of
property is respondeat superior, and *Wagner*, a § 101.021(2) claim, holds the
officer's official immunity bars it. The exception fits `usedByEmployee`; it
should not reach the premises route.

## Update (2026-12-11)

The claim now holds: `propertyRoute` applies official immunity to a claim for an
employee's use of property only. This rests on *DeWitt* and *Wagner*; § 101.021(2)
itself has no "personally liable" words.
