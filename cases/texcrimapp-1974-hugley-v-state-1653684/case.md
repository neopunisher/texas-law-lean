# Hugley v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 27 February 1974 (505 S.W.2d 914)
- CourtListener cluster: 1653684
- Block: `TxLaw.Rules.CR.StatementsAndSuppression` (former art. 38.22)

## Facts (from the opinion)

Appellant, tried for killing her husband, testified to one shot in self-defense.
On cross-examination the prosecutor read from State's Exhibit 2, a statement
bearing her signature, that she "shot my husband two times with a pistol", and
asked whether she had told Sergeant Klempa so. She did not remember. Klempa was
not called, the statement was not offered, and nothing showed that the
requirements of art. 38.22 had been met.

## What the court held

Impeaching her with a confession not shown to meet art. 38.22 was reversible
error. Reversed and remanded (also for jury argument outside the record).

> "In view of the fact that the State made no effort to show that the
> requirements of Art. 38.22, supra, had been met, we must hold that Whiddon v.
> State, supra, is controlling and calls for a reversal of this case."

Results checked:

1. The statement was not admissible to impeach her.

## Formalization notes

- Governing date: the opinion dates neither the offense nor the statement; the
  trial was before the 1973 decisions it cites. 1 January 1972 is used; any day
  before 29 August 1977 gives the same result.
- `custody.formallyArrested := true`: **an assumption**. The opinion does not say
  where the statement was taken; art. 38.22 reached only custodial confessions
  and the court applied it.
- `writing.showsWarnings := false`, `showsWaiver := false`, `warnings` empty:
  the State showed none.
- The result rests on the block's reading that before 1977 the statutory bar
  held against impeachment too.
