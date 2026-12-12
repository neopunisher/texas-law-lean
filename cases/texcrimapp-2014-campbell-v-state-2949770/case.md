# Campbell v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 16 April 2014 (PD review of Tex. App.—El Paso, No. 08-11-00159-CR)
- CourtListener cluster: 2949770
- Block: `TxLaw.Rules.PE.CriminalMischief`

## Facts (from the opinion)

On the night of 28 March 2009 Campbell set fire to an Arby's restaurant in
Haltom City with gasoline. The owner of the building testified that the
insurer treated it as a total loss of "somewhere around $400,000" and that it
would cost about $1,000,000 to build another such restaurant. Campbell was
convicted of arson and of criminal mischief with a pecuniary loss over
$200,000, and sentenced to ten years on each.

## What the court held

The court of appeals held the loss evidence insufficient and acquitted on the
criminal mischief count. The CCA reversed and reinstated the conviction.

> "sufficient to prove pecuniary loss greater than $200,000 by damage or destruction"

Results checked:

1. Criminal mischief by destroying the building, on the owner's replacement
   figure, is a first degree felony (§ 28.03(b)(7)).
2. The same on the insurance figure.

## Formalization notes

- Governing date: the fire, 28 March 2009 (after midnight it may be the 29th;
  the text is the same).
- `loss`: $1,000,000 (the owner's replacement estimate) and, separately,
  $400,000 (what the insurer treated as the loss, which may cover more than the
  building). Whether either proves the loss under § 28.06(a) is the question the
  court decided, and no block computes it. The test here is only the grade that
  follows from the figures.
- The building is not a habitation, school or place of worship.
- No `#rejected` statement: the reversed result (acquittal for want of proof)
  is a ruling on proof, which the block does not compute.
- Arson (§ 28.02) is not modelled.

## Analysis

Both claims hold, under today's text, which moved the first degree threshold of
§ 28.03(b)(7) from $200,000 (the text the court applied) to $300,000. Both
figures are above either threshold, so the report marks them stale but the
amendment does not change the answer. This is a weak test: it checks the value
band, not the sufficiency ruling. Not legal advice.
