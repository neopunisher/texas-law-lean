# Loch v. State

- Court: Court of Criminal Appeals of Texas
- Docket: PD-0894-18
- Decided: 28 April 2021
- CourtListener cluster: 4879492
- Block: `TxLaw.Rules.CR.PleasAndWaivers`

## Facts (from the opinion)

Loch, a Cambodian national, pleaded guilty to murder in 2016; a jury assessed
life and a fine. The court admonished him only on the punishment range, not on
deportation. He had earlier felony convictions in Florida and Texas that already
made him removable, and the evidence of guilt was strong. Nothing showed he had
been told the plea's immigration consequences.

## What the court held

The court of appeals held the omission harmful and reversed. The CCA reversed
it: since he was likely already subject to removal, and the evidence of guilt
was strong, his substantial rights were not affected.

> "Because Appellant was likely already subject to removal when he entered his
> guilty plea in this case, and because of the strong evidence of Appellant’s
> guilt"

Results checked:

1. The deportation admonishment was owed.
2. Its omission was harmless.
3. Rejected (court of appeals): the omission was reversible error.

## Formalization notes

- Governing date: the plea, in 2016 (day not given; 1 June stands in).
- `removableAnyway := true`: the court found a strong likelihood that he was
  already removable because of prior convictions. `didNotKnow := true`, the
  premise the court of appeals relied on; the CCA did not need to disturb it.
- The block takes `removableAnyway` as enough by itself for appeals decided from
  2013; the court also relied on the strength of the evidence, which the block
  has no field for.
- The block's `harm` was written with this case in view (its docstring and an
  example cite it), so agreement is a regression check more than an independent
  test.
