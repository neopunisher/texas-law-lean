# State v. Medrano

- Court: Court of Criminal Appeals of Texas (en banc)
- Docket: 527-99
- Decided: 6 February 2002 (67 S.W.3d 892)
- CourtListener cluster: 2335519
- Block: `TxLaw.Rules.CR.AppealsArrestAndStrikes` (art. 44.01(a)(5))

## Facts (from the opinion)

Medrano was charged with capital murder. Before trial the judge granted his
"Motion to Suppress In Court Identification" of the State's only witness, and
signed a written order. The State certified that it could not prosecute the case
without the witness's testimony and appealed. The El Paso Court of Appeals
dismissed for want of jurisdiction: the ruling came from a Rule 403 balancing,
so it was not a "suppression" in the sense of art. 44.01(a)(5).

## What the court held

Reversed, overruling *State v. Roberts*.

> "the State is entitled to appeal any adverse pretrial ruling which suppresses evidence, a confession, or an admission"

Results checked:

1. The State may appeal the order.
2. Rejected: it may not (the court of appeals).

## Formalization notes

- Art. 44.01 keys on the day the order was signed, which the opinion does not
  give. 1 June 1998 (order) and 5 June 1998 (notice) stand in; timeliness was not
  in dispute.
- The opinion describes the certification as saying the State could not
  prosecute without the testimony. It is read as the (a)(5) certification, made
  in time (`certified`).
- Jeopardy had not attached (pretrial, no plea).
- The order is `grantsSuppression` because on its face it granted a motion to
  suppress evidence. The block has no field for the ground of the ruling, so the
  Rule 403 point is not an input: the block follows this case by construction
  (the docstring of `grantsSuppression` cites it). The claim tests that the
  other conditions (writing, jeopardy, certification) are met and that nothing
  else blocks the appeal. Its counterpart is *State v. Roberts*
  (`texcrimapp-1996-state-v-roberts-1781142`), recorded there as disputed.
- Not legal advice.
