# Castillo v. State

- Court: Court of Criminal Appeals of Texas (en banc)
- Decided: 29 November 1995 (913 S.W.2d 529)
- CourtListener cluster: 2405723
- Block: `TxLaw.Rules.CR.AppealsArrestAndStrikes` (art. 35.16(b)(3))

## Facts (from the opinion)

Trial in July 1992 for possession of cocaine with intent to deliver. Venireman
Blaydes, once a drug agent, said he could not convict on the testimony of one
police officer alone: it would be "automatic" reasonable doubt, though with
corroboration, or two witnesses, he could. Some answers also suggested he would
disbelieve a single officer. The trial court granted the State's challenge for
cause; the court of appeals affirmed, relying on *Caldwell v. State*.

## What the court held

A venireman may set his threshold for reasonable doubt above the legal minimum
without showing a bias against the law, at guilt as at punishment (*Garrett*
extended; the contrary reliance on *Caldwell* rejected). Whether Blaydes was
also prejudging police credibility was left to the court of appeals on remand,
so the court did not finally decide the challenge.

> "A venireman who indicates he will set his threshold for reasonable doubt higher than the minimum allowed by law does not thereby demonstrate an inability to follow the law."

Result checked: a venire member who refuses to convict on one witness as a
matter of his own reasonable doubt is not challengeable by the State.

## Formalization notes

- The juror: stance `ownThresholdOfReasonableDoubt`, which is how the court
  characterized his answers. The court's remanded question (prejudging police
  credibility) is not encoded.
- Dated rule `challengeableOn`, ruling in July 1992.

## Analysis

The claim failed at first because the block had no stance for a higher threshold
of reasonable doubt about guilt. It now has one, added for this holding, so the
claim checks that the block states the holding more than it tests an independent
reading of art. 35.16(b)(3).

From background knowledge, not checked here: *Lee v. State*, 206 S.W.3d 620
(2006), later held such a venire member challengeable, so the stance may need a
second date.

Not legal advice.
