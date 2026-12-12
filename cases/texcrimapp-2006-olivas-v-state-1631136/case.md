# Olivas v. State

- Court: Court of Criminal Appeals of Texas
- Docket: PD-1936-04
- Decided: 4 October 2006 (203 S.W.3d 341)
- CourtListener cluster: 1631136 (cluster 2937443 is the slip opinion of the same case)
- Block: `TxLaw.Rules.PE.AssaultGrading`

## Facts (from the opinion)

On 12 December 2001 Olivas, whom Tunnell had left, drove up beside her truck
and fired twice; she heard "pops", thought he might have thrown rocks, and soon
found a bullet hole in the truck. She was frightened. Earlier messages and an
incident with a pistol had left her afraid of him. He was convicted of
aggravated assault by threat (indicted as using and exhibiting a firearm).

## What the court held

The court of appeals acquitted because she did not perceive the threat while it
was made. The CCA reversed: it left open whether perception is required,
because even if it is, she perceived some threat.

> "The fact that Ms. Tunnell perceived some threat of imminent bodily injury, coupled with the fact that appellant did use a firearm in threatening her, is sufficient to sustain his conviction for aggravated assault as charged in the indictment."

Results checked:

1. Aggravated assault, second degree.
2. Assault by threat is made out even on the reading that the victim must
   perceive it.
3. Rejected (court of appeals): no aggravated assault.

## Formalization notes

- Governing date: the shooting, 12 December 2001.
- `threatened` is the conduct of shooting at her truck; `threatMens` is
  intentional (the jury's verdict on the indictment's "intentionally,
  knowingly, and recklessly"; recklessness alone would not be a threat).
- `threatPerceived := true` follows the CCA's view of the evidence, which the
  court of appeals disputed. That disagreement is about the evidence, so the
  test of the rules is narrow: the grade, and that the perception reading of
  `s2201a2` is met. With `threatPerceived := false` the block's default reading
  gives the same grade (`CaseLaw.threatNeedNotBePerceived`), which this opinion
  did not decide.
- No tie is given to the victim: dating did not count before 1 September 2005.
- Not checked: stalking and evading arrest.
- The checker marks claim 2 (`s2201a2`) stale only because that helper takes no date; the
  block's dated functions use the same helper for every day.

Not legal advice.
