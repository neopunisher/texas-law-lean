# State v. Boseman

- Court: Court of Criminal Appeals of Texas (en banc)
- Docket: 504-91, 505-91
- Decided: 8 April 1992 (830 S.W.2d 588)
- CourtListener cluster: 1766556
- Block: `TxLaw.Rules.CR.AppealsArrestAndStrikes` (art. 44.01)

## Facts (from the opinion)

A municipal judge dismissed two complaints of furnishing alcohol to a minor on
13 October 1989. On 18 October an assistant city attorney filed the State's
notice of appeal. The county attorney's affidavit deputizing the assistant and
ratifying the notice was dated 13 November 1989.

## What the court decided

The court of appeals held the appeal properly and timely made. The Court of
Criminal Appeals reversed: the prosecuting attorney had neither signed nor
expressly authorized the notice within the fifteen days. It assumed, without
deciding, a right of appeal from the municipal court.

> "the State lost the opportunity to appeal when the fifteen day window of
> opportunity closed without the county attorney's personal and express
> authorization of this specific notice of appeal."

Results checked:

1. The appeal was not made by the prosecuting attorney and could not be
   maintained.
2. The county attorney's authorization of 13 November came too late.
3. Rejected (court of appeals): the State's appeal was properly and timely made.

## Formalization notes

- Governing date: the dismissals of 13 October 1989 (15-day period; the last
  day was Saturday 28 October, so Monday 30 October).
- The assistant city attorney is `Signer.otherLawyer`; the block's docstring
  names this case there, so claim 1 tests the encoding the block was written
  around.
- The late ratification is encoded as an expressly authorized notice filed on
  13 November, the day the authority first existed.
- Not modelled: whether art. 44.01 reaches municipal court dismissals (not
  decided).
