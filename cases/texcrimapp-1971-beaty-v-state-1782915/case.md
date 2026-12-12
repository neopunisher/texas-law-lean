# Beaty v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 27 April 1971 (466 S.W.2d 284)
- CourtListener cluster: 1782915
- Block: `TxLaw.Rules.CR.PleasAndWaivers`

## Facts (from the opinion)

On 8 June 1970 Beaty waived a jury and pleaded guilty before the court in two
automobile theft cases (nos. 78077 and 80141), heard together; six years in
each. All the evidence was stipulated. He waived in writing the appearance,
confrontation and cross-examination of the witnesses, but most stipulated
evidence was dictated orally into the record. In no. 78077 the only compliant
evidence was the written statement of one Jimmerson, arrested with the car, that
Beaty told him the car was Beaty's and asked him to drive it back. In no. 80141
the only written evidence was Beaty's unsworn extrajudicial written confession;
its predicate and everything else were orally stipulated. Beaty never testified
under oath.

## What the court decided

Both judgments reversed. Oral stipulations do not count, Jimmerson's statement
alone is not enough, and an extrajudicial confession standing alone does not
support a plea (it may aid proof of the corpus delicti but does not alone
establish it).

> "Oral stipulations will not suffice in cases tried under the provisions of
> Article 1.15, supra whether the plea before the court is not guilty"

## Formalization notes

- Governing date: the pleas, 8 June 1970.
- Theft elements used: taking the automobile; without the owner's consent; with
  intent to deprive.
- Jimmerson's statement is read as showing none of the three: it repeats Beaty's
  own claim of ownership.
- The oral stipulations are given to the State as covering every element.
- The confession is entered as `.documents` (the block has no extrajudicial
  confession form) covering all three elements, since a confession admits them.
  Court approval and filing are assumed met, in the State's favour.

## Analysis

The claims on oral stipulations and on no. 78077 hold. The claim on no. 80141
**fails**: the block counts the unsworn written confession as documentary
evidence and finds the proof sufficient. The court's ground is the
corroboration rule (an extrajudicial confession alone does not establish the
corpus delicti; Franklin v. State, 140 Tex.Cr.R. 251), which is case law applied
to art. 1.15's "sufficient evidence to support the same" and which the block
does not model. This is a gap in the block, not a disagreement between the court
and the statute, so it is left failing and not marked disputed.

## Block review (later)

The analysis above describes the block before this review. Fixed. `Proof.extrajudicialConfession` was added, and `sufficientEvidence` requires other countable evidence beside it (`corroborated`), reading "sufficient evidence" in art. 1.15 as this court did. The No. 80141 claim holds.
