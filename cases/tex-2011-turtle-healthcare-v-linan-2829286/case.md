# Turtle Healthcare Group v. Linan

- Court: Supreme Court of Texas (per curiam)
- Docket: 09-0613
- Decided: 25 February 2011
- CourtListener cluster: 2829286
- Block: `TxLaw.Rules.CP.CommonClaims` (§ 1, CPRC §§ 74.001, 74.351)

## Facts (from the opinion)

Turtle supplied Maria Linan's ventilator, and its respiratory therapist made
regular visits to see that it worked. In July 2005, before a hurricane, her
mother asked for an oxygen tank and two more external batteries; Turtle brought
the tank and one battery. The power failed, and later the ventilator stopped
and Maria died. Her family sued Turtle for negligence in operating and
maintaining the ventilator and in delivering a defective ventilator and
batteries. They served no expert report. The trial court held the claims were
not health care liability claims. The court of appeals held the battery claims
were not, and the others were.

## What the court decided

All the claims rest on the same facts and cannot be split.

> "all the claims are subject to the TMLA and must be dismissed because no
> expert report was served."

Results checked:

1. The claim is a health care liability claim.
2. It must be dismissed, with fees to be considered.
3. Rejected: the trial court's holding that § 74.351 does not reach it.

## Formalization notes

- The filing date is not stated (after July 2005); 1 October 2005 is a stand-in,
  and the decision date is any day after the deadline.
- Turtle's status as a health care provider was not disputed.
- `duringPatientCare := true` rests on the therapist's visits and the
  ventilator being supplied for Maria's care. `careStandardBears := true` is a
  judgment: the court of appeals thought lay knowledge enough for batteries.
  No *Ross* safety factor is entered, so the result rests on the health-care
  route.
- The no-splitting rule itself is built into the block (the theory pleaded is
  not a field), so it cannot be tested as such. The claim that battery failure
  stands alone is not entered separately.
- The court also relied on the court of appeals' unchallenged holding that the
  other claims were health care liability claims.

Not legal advice.
