# State v. Beam

- Court: Supreme Court of Texas (per Jefferson, C.J.)
- Docket: No. 06-0974
- Decided: 1 June 2007 (226 S.W.3d 392)
- CourtListener cluster: 894861
- Also in the sample as cluster 3008443 (the slip opinion, same case)
- Blocks: `TxLaw.Rules.CR.CriminalLimitations`,
  `TxLaw.Rules.CR.ExpunctionWaitingPeriods`

## Facts (from the opinion)

Beam was arrested on 20 June 2005 and charged with a misdemeanor. Under a plea
agreement the charge was later dismissed and she got deferred adjudication on
the lesser charge of disorderly conduct (Penal Code § 42.01(a)). On 16 February
2006 she petitioned for expunction under former art. 55.01(a)(2). The record
gives no offense date; the court assumed 20 June 2005. The trial court granted
the petition and the court of appeals affirmed.

## What the court decided

Reversed and rendered for the State. The requirement that limitations have
expired (former art. 55.01(a)(2)(A)(i)) applies to misdemeanors as well as
felonies:

> "Even though Beam was arrested for a misdemeanor offense, she must wait until the two-year limitations period expires on June 20, 2007 before she may seek expunction"

Results checked:

1. A misdemeanor carries two years from commission.
2. Limitations had not expired when the petition was filed, and was still open
   on 20 June 2007.
3. No expunction on 16 February 2006.
4. Expunction granted (court of appeals, reversed): should not follow.

## Formalization notes

- Governing date: the assumed offense date, 20 June 2005.
- The class of the misdemeanor is not stated. It was above disorderly conduct
  ("lesser charge"), so `grade := .classB`; Class A gives the same results.
- `limitationsExpired` is computed from `CriminalLimitations.timely` for the
  filing day, not typed in.
- Whether a misdemeanor information was presented is not stated in terms ("the
  charge was later dismissed"). Both readings are claimed: presented and
  dismissed with no art. 55A.053(a)(2) ground, and nothing presented.
- The block models Chapter 55A (effective 2025), not former art. 55.01. The
  result agrees here for a different reason: 241 days had passed, less than the
  year art. 55A.052(a)(2) asks. The court's rule itself is gone: under art.
  55A.052 a Class A or B arrest with nothing presented qualifies after a year
  whether or not limitations has run (§ 55A.052(b) as the block reads it). No
  dated version of art. 55.01 is modelled.
- The court says the period "expires on June 20, 2007". By the block (art.
  12.04 leaves out both the offense day and the presentment day) the last day
  to present is 21 June 2007. Nothing in the case turns on that day.
