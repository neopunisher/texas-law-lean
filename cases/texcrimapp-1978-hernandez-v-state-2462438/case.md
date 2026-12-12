# Hernandez v. State

- Court: Court of Criminal Appeals of Texas (second motion for rehearing)
- Decided: 12 April 1978
- CourtListener cluster: 2462438
- Block: `TxLaw.Rules.CR.AppealsArrestAndStrikes` (art. 35.16)

## Facts (from the opinion)

Delivery of heroin, 22 February 1975; life under § 12.42(d). On voir dire venire member
Abel said she did not believe a police officer would tell a willful falsehood on the stand,
under any circumstances; three of the four State witnesses were officers. She also said a
prior record would seem to her some evidence of guilt, and at the end said she could be fair.
The defense challenge for cause was overruled. The defense used a peremptory strike on her,
exhausted its strikes, asked for another, was refused, and would have struck venire member
Carroll.

## What the court held

The challenge for cause (bias against the defendant, then art. 35.16(a)(8)) should have been
sustained; with the peremptory steps taken, reversed and remanded.

> "we hold that appellant’s challenge for cause was improperly overruled"

Results checked:

1. Abel was challengeable for cause by the defense, on the bias ground.
2. The denial reverses (error preserved).

## Formalization notes

- Her testimony about police officers is entered as `fixedOnWitnessCredibility` (would not
  believe an officer could lie "Under any circumstances"). The block treats that as the
  bias ground, now (a)(9), then (a)(8).
- `biasTowardDefendant` is left false, although she also answered "Yes, sir" to having "some
  bias or prejudice against the defendant": the court rested on the police testimony, and
  the claim should turn on it.
- `vacillates := false`: her answers on officers did not waver. Her closing statement that
  she could be fair could be read as equivocation; with `vacillates := true` the block
  would defer to the trial court (*Granados*, 2002) and not reverse. The 1978 court gave no
  such deference.
- Preservation: "objectionable juror sat" is Carroll, whom the appellant wanted to strike
  and could not.
- Trial date not given; the offense date is used as the governing date. The block's dated
  rule (`challengeableOn`) starts 26 August 1991, so the claims read today's text.

Not legal advice.
