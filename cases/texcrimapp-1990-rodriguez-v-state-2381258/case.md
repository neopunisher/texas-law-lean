# Rodriguez v. State

- Court: Court of Criminal Appeals of Texas (en banc)
- Docket: 1114-87
- Decided: 21 November 1990 (799 S.W.2d 301)
- CourtListener cluster: 2381258
- Blocks: `TxLaw.Rules.CR.PleasAndWaivers`, `TxLaw.Rules.PE.EvadingArrest`

## Facts (from the opinion)

An information alleged that on or about 28 January 1986 Rodriguez intentionally
and knowingly fled from Patrolman McFarlen, who was lawfully attempting to
arrest him, and that he knew her to be a peace officer. It did not allege that
he knew she was attempting to arrest him. He did not object to it before trial;
he first raised the defect at oral argument on appeal. The jury charge did
require knowledge of the attempt.

## What the court decided

The court of appeals held the information fundamentally defective and ordered
it dismissed. The CCA reversed: the missing element is a defect of substance,
but the information was still an information, and art. 1.14(b) forfeits an
objection not made before trial.

> "Thus, the information failed to allege one element of the offense of evading arrest."

Results checked:

1. The defect is forfeited; it cannot be raised on appeal.
2. The information's three allegations (flight, lawful attempt to arrest,
   knowledge that she was a peace officer) do not allege every element of
   evading arrest.

## Formalization notes

- Governing date: the offense, 28 January 1986. The information's presentment
  date is not given; 1 February 1986 stands in (any date from 1 December 1985
  gives the same result). The trial date is not given and does not matter since
  there was no objection.
- `defect := .missingElement` is the State's admission and the Court's reading
  of the information on its face.
- The second result is tested by giving `a` exactly what the information
  alleged, and nothing it did not.

## Analysis: a real finding (claim 2 fails)

`EvadingArrest.a` returns true on the three allegations: the block has no
element for the actor's knowledge that the officer is *attempting to arrest or
detain* him (`knowsWhoPursuerIs` is only about who the pursuer is). The words
now are "intentionally flees from a person he knows is a peace officer or
federal special investigator attempting lawfully to arrest or detain him"; in
1986, "from a person he knows is a peace officer attempting to arrest him".
The grammar lets "knows" govern the whole of "is a peace officer attempting
... to arrest", and this opinion, following *Jackson v. State*, 718 S.W.2d 724
(Tex. Crim. App. 1986), treats that knowledge as an essential element ("a
defendant’s knowledge that a police officer is trying to arrest him" is an
essential element). *Johnson v. State* (1982, cluster 1622420) had held the
other way, which is the reading the block follows. The block, not the
formalization or the court, appears to be off. Suggested fix, not made here: a
`Conduct` field such as `knowsAttemptingArrestOrDetention`, required by `a`.

The check marks the claim stale because § 38.04 has been amended since 1986;
the current words quoted above have the same structure on this point.

Not legal advice.
