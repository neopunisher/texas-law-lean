# Aguirre-Mata v. State

- Court: Court of Criminal Appeals of Texas (en banc)
- Docket: 2115-00
- Decided: May 14, 2003 (125 S.W.3d 473)
- CourtListener cluster: 1384959
- Block: `TxLaw.Rules.CR.PleasAndWaivers`

## Facts (from the opinion)

Aguirre-Mata pleaded guilty to possession of a controlled substance with intent
to deliver and a jury gave him the maximum, 99 years and a $250,000 fine. The
record does not show that the court admonished him on the range of punishment.
The record contains references to the correct range and nothing showing he was
unaware of it. He spoke mostly Spanish and an interpreter was sworn.

## What the court held

Reaffirmed that the omission is nonconstitutional error under Tex. R. App. P.
44.2(b), and affirmed the court of appeals' finding that it was harmless.
Johnson, J. (joined by Price, J.), and Holcomb, J., dissented.

> "The record contains references to the correct punishment range and there is
> nothing in the record that shows appellant was unaware of the consequences of
> his plea or that he was misled or harmed."

## Formalization notes

- Governing date: the plea. Its day is not stated (the first court of appeals
  decision was 1998); January 1, 1997 stands in.
- `knewAnyway := true` is read from "the record contains references to the
  correct punishment range" and the absence of anything showing he was unaware.
  The opinion does not say what he heard or understood himself, so this is the
  court's reading of the record more than a raw fact. With it false the block
  would give `weighed`.
- The due process (Boykin) holding is not modelled.
- The dissent's structural-error view is recorded as `#rejected`.
- Not legal advice.
