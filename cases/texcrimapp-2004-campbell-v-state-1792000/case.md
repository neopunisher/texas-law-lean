# Campbell v. State

- Court: Court of Criminal Appeals of Texas (en banc)
- Docket: 081-03
- Decided: 27 October 2004 (149 S.W.3d 149)
- CourtListener cluster: 1792000
- Blocks: `TxLaw.Rules.CR.JuryChargeAndPunishment` (art. 37.09),
  `TxLaw.Rules.HS.ControlledSubstanceDelivery` (§ 481.112)

## Facts (from the opinion)

On 15 June 2000 police stopped a Cadillac in which Campbell was a passenger. In
a backpack on the back seat they found two baggies holding 8.64 grams of
methamphetamine, small empty baggies, scales and syringes. He was convicted of
possession with intent to deliver 4 grams or more but less than 200 grams
(§ 481.112). At trial he testified that the backpack and its drugs belonged to
his wife, but that on the same day he had possessed less than one gram of
methamphetamine in a toolbox at the motel where he had been picked up. Police
never found the toolbox drugs. He asked for a lesser-included instruction on
possession of less than one gram. It was refused.

## What the court held

Affirmed: possession of the toolbox methamphetamine is not a lesser-included
offense of possession with intent to deliver the methamphetamine found in the
backpack, so no instruction was due. Simple possession is ordinarily included
in possession with intent to deliver, but here there were two separate acts of
possession.

> "the alleged possession to which Appellant confessed is a separate offense,
> unrelated to the crime for which he was charged."

Results checked:

1. The toolbox possession is not included under art. 37.09.
2. Simple possession of the backpack drugs would be included (the court's
   general rule).
3. No instruction on the toolbox possession (appellant's position rejected).
4. 8.64 grams possessed with intent to deliver falls in § 481.112(d), the band
   of the conviction.

## Formalization notes

- Governing date: the offense, 15 June 2000.
- Each offense's `elements` name which drugs must be proved: the backpack
  methamphetamine for the offense charged and for claim 2, the toolbox
  methamphetamine for the offense requested. That the two were different
  quantities in different places is a fact in the opinion; whether one offense
  includes the other is left to `lesserIncluded`.
- This takes the identity of the drugs charged from the proof at trial, as the
  court did ("the elements of the offense actually charged ... and ... the proof
  actually presented at trial"). The block's docstring follows the later
  pleadings-only first step (*Hall v. State*, 2007), and the opinion does not
  say the indictment named the backpack. With charged elements that say only
  "possessed methamphetamine", the block would call the requested offense
  included. The result therefore depends on this choice.
- Mental state: "knowingly" for both (§ 481.112(a); § 481.115(a) says
  "knowingly or intentionally", so knowing suffices).
- `appellant` is his testimony as a version of events: he did not possess the
  backpack drugs. It would meet the second step for the toolbox drugs, so the
  claim 3 result turns on the first step alone.
- Not modelled: the concurrences' analyses (election between acts, extraneous
  offenses) and *Rankin v. State*.
