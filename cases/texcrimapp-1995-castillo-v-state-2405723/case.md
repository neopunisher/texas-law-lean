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

- The juror: stance `neverConvictOnKindOfEvidence`, the nearest the block has to
  "would never convict on one officer's testimony alone". The court's remanded
  question (prejudging police credibility) is not encoded.
- Dated rule `challengeableOn`, ruling in July 1992.

## Analysis: the claim fails

The block has no stance for a higher threshold of reasonable doubt about guilt.
Its stance for wanting more than the legal minimum,
`wantsMoreProofOfDangerousness`, is limited to the punishment question, and
*Castillo* calls the split between guilt and punishment on this point a
"distinction without a difference". Using that stance would make the
claim hold, but it is not what Blaydes said. The nearest stance on the facts,
`neverConvictOnKindOfEvidence`, makes him challengeable, which is the
*Caldwell* reading this court refused for a 1992 ruling. The statute says only
"bias or prejudice against any phase of the law upon which the State is
entitled to rely". From background knowledge, not checked here: *Lee v. State*,
206 S.W.3d 620 (2006), later held such a venire member challengeable, so the
block's answer may be right today and wrong for 1995 to 2006. Suspected gap for
the block's author: a stance for this, dated by the change in case law.

Not legal advice.
