# McCall v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 25 October 2023 (not designated for publication)
- CourtListener cluster: 9435862
- Block: `TxLaw.Rules.CR.AppealsArrestAndStrikes` (art. 35.16)

## Facts (from the opinion)

Capital murder of a police officer (February 2018), death sentence. The defense
complained of the denial of its challenges to Davidson, Brasher, Ashcraft and
Rogers, and of the grant of the State's challenge to Debra Solomon.

- Davidson leaned toward believing police but said he could tell if their
  account did not match what happened; he gave little weight to youth and
  upbringing as mitigation, without the law having been explained.
- Solomon wrote that she would need "one-hundred percent proof". After the law
  was explained she said both that she could follow it and that she would be
  tempted to hold the State to certainty. The trial court found she would hold
  the State to a higher burden and was vacillating.
- The defense used its fifteen strikes, got two more of three asked for, struck
  all four complained-of venire members, and an unacceptable juror sat.

## What the court decided

Davidson and Brasher were properly kept. Because two extra strikes were
granted, harm needed three erroneous denials, so even assuming error as to
Ashcraft and Rogers there was none. Excusing Solomon was no error. Affirmed.

> "Accordingly, even if we assume that the trial court erred in denying
> Appellant's challenges for cause to the two remaining venire persons at issue,
> Appellant cannot show harm."

Results checked:

1. Davidson was not challengeable by the defense.
2. Excusing Solomon at the State's request is upheld.
3. A denial assumed to be erroneous (Ashcraft), properly preserved, does not
   reverse, two extra strikes having been granted.

## Formalization notes

- Governing date: the rulings at voir dire. The day is not stated; 1 January
  2020 stands in.
- Davidson: `slightlyFavorsWitnessClass` and `evidenceNotMitigating`.
- Ashcraft's answers are not in the opinion; the court assumed error. The
  juror here is given one disqualifying stance (`alwaysDeath`) only to carry
  that assumption.
- Preservation: every step the block asks about is stated (strikes exhausted,
  more asked for and refused, Meredith seated), with two extra strikes granted
  (`extraStrikesGranted`) and the one assumed error (`erroneousDenials`).
- Solomon: no `Stance` says "would require more than proof beyond a reasonable
  doubt". `wouldNotRequireReasonableDoubt` is the opposite fault,
  `neverConvictOnKindOfEvidence` is about kinds of evidence and
  `wantsMoreProofOfDangerousness` is the *Garrett* non-ground. Her answers are
  therefore recorded only as vacillation, and claim 2 is proved by deference
  alone. The State could not be shown to have a ground under (b)(3) with this
  block, though the court has said such a juror is challengeable (the footnote
  in *Fuller*, cluster 2946916, quoting *Jacobs v. State*).

## Analysis

Claims 1 and 2 are proved. Claim 3 fails: `denialReverses` asks only whether
the juror was challengeable and the five preservation steps were taken, and
`Preservation` has no field for additional peremptory strikes the court
granted. The rule applied here (and stated in *Green*, cluster 2946035, and
*Renteria*, cluster 2945069) is that with n extra strikes the appellant must
show at least n + 1 erroneous denials (*Mason v. State*, 905 S.W.2d 570;
*Newbury v. State*, 135 S.W.3d 22). The formalization has nowhere to put the
fact and the block gives reversal where the court gave none: a gap in the block.
Left failing. The opinion is unpublished.

## Block change since the analysis above (December 2026)

`Preservation` now has `extraStrikesGranted` and `erroneousDenials`, and
`denialReverses` asks for more wrong denials than extra strikes. The case sets
them, and claim 3 holds. `Stance.requiresMoreThanReasonableDoubt` also now
states the fault alleged of Solomon; the case still records only her
vacillation, so claim 2 still rests on deference.
