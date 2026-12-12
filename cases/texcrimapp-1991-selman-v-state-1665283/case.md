# Selman v. State

- Court: Court of Criminal Appeals of Texas (en banc)
- Decided: 13 March 1991; rehearing overruled 17 April 1991 (807 S.W.2d 310)
- CourtListener cluster: 1665283
- Block: `TxLaw.Rules.CR.StatementsAndSuppression` (art. 38.14)

## Facts (from the opinion)

Selman and Barnes, indicted separately for conspiring to murder Danny Doyle
for pay, were tried together. Selman testified in his own defense; neither the
State nor Barnes called him. At Barnes's request the jury was told that Selman
was an accomplice as a matter of law whose testimony needed corroboration. The
offense date is not given.

## What the court held

Affirmed the court of appeals' reversal of Selman's conviction. Selman was an
accomplice as a matter of law by reason of the indictment, but Barnes was not
entitled to the instruction, because only testimony the State calls and relies
on must be corroborated, and the instruction was a prejudicial comment on the
weight of the evidence.

> "accomplice-witness testimony must be corroborated and the jury so instructed only when the State calls the witness and seeks to rely on such witness's testimony"

Results checked: Selman's status; no accomplice instruction about him.

## Formalization notes

- Selman: indicted for the same offense (`chargedSameOrLesser`); he did testify
  at trial.
- No field of `Witness` says who called the witness.
- Offense date: not given; 1 January 1985 stands in (art. 38.14 unchanged since
  1965).

## Analysis: the second claim fails (a real finding)

The block gives `instructAccomplice`. The court held no instruction: testimony
of a witness for the defense, here the accused testifying for himself, is not
accomplice testimony that art. 38.14 reaches. The statute says "A conviction
cannot be had upon the testimony of an accomplice unless corroborated", and a
conviction is had upon testimony the State relies on. Suspected block gap:
`corroborationRequired` and `accompliceCharge` have no condition that the State
called the witness.

## Stale marks

The checker marks 2 of 2 claims stale because the block also reads
arts. 38.22 and 38.23, amended after the governing date, and these claims use no
dated rule (art. 38.14 has none). Those amendments do not touch art. 38.14,
which the block says is unchanged since 1965, so the marks are not findings. The 1 failing claim above is therefore listed by the
checker as "stale, fails"; the disagreement does not depend on any later
amendment.

Not legal advice.

## Block change since the analysis above (December 2026)

`Witness` now has `calledByState`; it is false for Selman. Both claims hold.
