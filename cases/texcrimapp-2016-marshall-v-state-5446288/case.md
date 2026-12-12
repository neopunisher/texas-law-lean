# Marshall v. State

- Court: Court of Criminal Appeals of Texas
- Docket: PD-0510-14 (and PD-0509-14, dismissed as improvidently granted)
- Decided: 13 January 2016 (479 S.W.3d 840)
- CourtListener cluster: 5446288
- Block: `TxLaw.Rules.PE.AssaultGrading`

## Facts (from the opinion)

The opinion says that on September 5, 2005, Patrick Marshall and his wife,
Shawne, fought. In the bedroom he pushed her onto the bed, straddled her and
held a pillow down over her face. She testified that the pillow affected her
breathing and that she could not take deep breaths, though she never passed out
and never lost all ability to breathe. He was convicted of assault against a
family member under § 22.01(b)(2)(B) (impeding breathing). The application
paragraph of the charge left out the words "bodily injury".

## What the court decided

The court of appeals held the evidence sufficient but found the omission
egregiously harmful. The CCA agreed that the charge was wrong but held the harm
not egregious, because impeding normal breathing is itself bodily injury, and
held the evidence sufficient for the third-degree assault.

> "By finding that Marshall impeded Shawne’s breathing, the jury found bodily injury per se."

Results checked:

1. Impeding breathing, with no other pain or injury shown, is bodily injury.
2. The assault on his wife by impeding breathing is a third-degree felony.

## Formalization notes

- **The date.** The opinion prints September 5, 2005. Subsection (b)(2)(B),
  under which Marshall was convicted, was added by H.B. 2066 (81st Leg., 2009),
  effective 1 September 2009, for offenses committed on or after that day
  (read in `data/raw/session-laws/81R/HB02066F.htm`). The printed year cannot
  be right for this charge; it is probably a slip for 2010, which I have not
  verified from the record. The claims use 5 September 2010 as a stand-in (any
  day from 1 September 2009 gives the same result). On the printed date the
  block gives a Class A misdemeanor, recorded as an `example` in `Case.lean`.
- `impededBreathing := true` is the jury's finding, which the court held the
  evidence supports. No pain, illness or other impairment is entered, so that
  the per se point is what is tested.
- `injuryMens := knowing`: the charge was "intentionally, knowingly, or
  recklessly"; any of the three gives the same result.
- `tie := spouse` from "his wife".
- Not modelled: jury-charge error and *Almanza* harm (`CR.JuryChargeAndPunishment`
  takes the degree of harm as an input, so claiming it would restate the court).
  The separate aggravated-assault conviction was not decided.

Not legal advice.
