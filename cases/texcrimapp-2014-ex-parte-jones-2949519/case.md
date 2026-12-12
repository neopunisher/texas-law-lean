# Ex parte Jones

- Court: Court of Criminal Appeals of Texas
- Docket: PD-1158-13
- Decided: 4 June 2014
- CourtListener cluster: 2949519
- Block: `TxLaw.Rules.PE.EvadingArrest`

The same decision is also CourtListener cluster 2949520.

## Facts (from the opinion)

Jones was indicted for evading arrest with a motor vehicle after 1 September
2011, as an actor with no prior evading conviction. He sought habeas relief
before trial: S.B. 1416 (82nd Leg.), which raised a first vehicle flight from a
state jail felony to a third degree felony, violated the single-subject rule.

## What the court held

Affirmed the denial of relief. S.B. 1416 does not violate the single-subject
rule, so the offense is punishable as a third degree felony:

> "Thus, if appellant is incorrect in his constitutional challenge, then the
> amendment is valid and his offense is punishable as a .third-degree felony,
> but if he is correct, then his offense is punishable as a state-jail felony."

(The stray period is in the text as fetched.)

Results checked:

1. A first vehicle flight under S.B. 1416's subsection (b) is third degree.
2. Not a state jail felony (the appellant's position).

## Formalization notes

- **Which (b).** The section prints two subsections (b). S.B. 1416 is the act
  that added the tire deflation device, so it is the second printed one (`v2`).
- **Date.** The offense date is not given; the day the amendment took effect
  stands in.
- **What the court did not decide.** The first printed (b), from another 2011
  act, gives a state jail felony on these facts. The opinion's footnotes mention
  another 2011 bill (H.B. 496) but the court does not take up how the two
  versions fit together, which is the block's open question
  `whichSubsectionBGoverns`. The claim is about `v2`, and `harmonized` (the
  higher of the two, which the block computes but does not adopt) agrees. This
  decision is evidence that the Court of Criminal Appeals treated the third
  degree grade as current law, not a holding between the versions.
- The single-subject rule itself (Tex. Const. art. III, § 35) is not computed by
  any block used here.
- Not legal advice.
