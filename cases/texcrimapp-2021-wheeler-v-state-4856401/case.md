# Wheeler v. State

- Court: Court of Criminal Appeals of Texas
- Docket: PD-0388-19
- Decided: 10 February 2021
- CourtListener cluster: 4856401
- Blocks: `TxLaw.Rules.CR.StatementsAndSuppression`

## Facts (from the opinion)

On 9 July 2016 a Pantego officer arrested Wheeler for DWI. Wheeler refused a
breath or blood test. The officer filled in an affidavit for a blood search
warrant, signed it and never swore to it before anyone, knowing it had not been
sworn. The magistrate, not noticing, signed the jurat and the warrant, and the
officer executed it.

## What the court decided

The trial court applied the good-faith exception of art. 38.23(b). The court of
appeals reversed and the Court of Criminal Appeals affirmed the reversal: an
officer who executes a warrant he knows rests on an unsworn affidavit does not
act in objective good faith, and the blood evidence must be suppressed.

> "no objectively-reasonable officer would execute a search warrant knowing that
> it was procured through an unsworn probable-cause affidavit. Accordingly, the
> good-faith exception does not apply and the statutory exclusionary rule
> prohibits admission of the blood evidence"

Results checked:

1. The good-faith exception does not apply.
2. The blood evidence is excluded.
3. Rejected (trial court): good faith lets the evidence in.

## Formalization notes

- Governing date: the blood draw, 9 July 2016.
- `affidavitSworn := false` and `officerKnewDefect := true`: the officer
  testified that he understood the facts had not been sworn. His belief that
  department policy needed no oath is not good faith on the objective standard.
- The other `Warrant` features keep their good defaults: the magistrate found
  probable cause and was neutral.
- The block cites this case in the docstring of `s3823b`, so the test is of a
  rule written with it in view.
