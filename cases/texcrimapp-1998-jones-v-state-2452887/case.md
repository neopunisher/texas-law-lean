# Jones v. State

- Court: Court of Criminal Appeals of Texas (en banc)
- Decided: 16 September 1998 (982 S.W.2d 386)
- CourtListener cluster: 2452887
- Blocks: `TxLaw.Rules.CR.AppealsArrestAndStrikes` (art. 35.16),
  `TxLaw.Rules.CR.StatementsAndSuppression` (art. 38.14)

## Facts (from the opinion)

Capital murder of 13 April 1993, tried in March 1995. Veniremember Snyder said
she would be more skeptical of an accomplice witness than of other witnesses
but could accept the testimony if she believed it. The State's challenge for
cause was granted. At punishment Jamoan Martin testified about another murder
appellant committed, and no accomplice-witness instruction was given.

## What the court held

The challenge should not have been granted (the error was harmless, and
*Payton v. State* was overruled on that). No accomplice instruction was needed
for punishment-stage testimony about an extraneous offense.

> "Thus, Snyder was not challengeable for cause simply because she stated she would be more skeptical of accomplice witnesses than of witnesses generally."

> "The accomplice witness rule embodied in Article 38.14 does not apply to testimony offered to prove extraneous offenses at the punishment stage of a capital murder trial."

Results checked: Snyder not challengeable; the grant not upheld; no accomplice
charge or corroboration requirement for Martin.

## Formalization notes

- Snyder: stance `slightlyFavorsWitnessClass`, the block's "lean a little
  toward a class of witnesses". The State's other three theories (her view of
  "society", her first statement about the burden of proof) have no stance; the
  court rejected them too.
- The harm holding overruling *Payton* is not modelled.
- Martin: `onlyExtraneousAtPunishment`; taken to be an accomplice in that
  offense (`affirmativeAct`, `sharedIntent`), which is what the requested
  instruction assumed.

## Stale marks

The checker marks 3 of 4 claims stale because they use no dated rule and each
block also reads other articles amended after the governing date (arts. 44.01,
14.01 and 15.17 in one; arts. 38.22 and 38.23 in the other). Neither art.
35.16(a) and (b)(3) as applied here nor art. 38.14 changed in a way that
touches these results (art. 35.16 was reworded in 2005 without changing reach,
as the block reports), so the marks are not findings.

Not legal advice.
