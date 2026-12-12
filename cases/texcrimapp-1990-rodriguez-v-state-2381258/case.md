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
- The second result is tested by giving `aOn` (the 1973 text) exactly what the
  information alleged: knowledge of the attempt is set false.

## Analysis: the earlier finding, now fixed

`EvadingArrest.a` had no element for the actor's knowledge that the officer was
attempting to arrest or detain him, so it returned true on the three
allegations. The block now has `knowsAttemptingArrestOrDetention`, set false in
`alleged` because the information did not plead it. The claim is checked with
the dated rule `aOn`, which reads the 1973 text in force on 28 January 1986:
"from a person he knows is a peace officer attempting to arrest him" (quoted in
the concurrence in *Johnson v. State*, 1982, cluster 1622420). Reading "he
knows" to reach the attempt follows this opinion; the *Johnson* majority had
held otherwise.

Not legal advice.
