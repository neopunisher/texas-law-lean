# White v. State

- Court: Court of Criminal Appeals of Texas (en banc)
- Docket: 69332
- Decided: 15 February 1989 (779 S.W.2d 809)
- CourtListener cluster: 1775286
- Block: `TxLaw.Rules.CR.StatementsAndSuppression`

## Facts (from the opinion)

Capital murder in the course of robbery, Houston, 1 March 1977. White was
arrested in Myrtle Beach, South Carolina, on 8 March 1977 and interviewed there
that morning by South Carolina officers. He read aloud and signed a warning
form (State's Exhibit 28): right to remain silent; anything said "can and will
be used against you in a court of law"; right to a lawyer, present during
questioning; a lawyer appointed if he could not afford one; right to stop at any
time. He waived and signed a written confession. No issue of voluntariness was
made before the jury.

## What the court held

The confession was properly admitted: the warnings need not copy the statute.

> "We also agree, as a matter of law, that there was substantial compliance with
> Art. 38.22, supra."

No § 6 instruction was owed, there being no voluntariness issue before the jury.
Affirmed (death sentence).

Results checked:

1. The warnings on Exhibit 28 satisfy art. 38.22 § 2(a).
2. The written statement meets § 2 and was admissible.
3. No § 6 voluntariness instruction was required.

## Formalization notes

- Governing date: the statement, 8 March 1977. The opinion applies the five
  warning § 2 text, which the block dates from 29 August 1977; for 8 March 1977
  the block applies former art. 38.22. Both are checked.
- The form's "used against you in a court of law" is entered as (a)(2)
  (`usedInCourt`), not (a)(1) (`usedAtTrial`); the block takes either for both
  (`usedAgainstEquivalent`).
- "Have him present with you while you are being questioned" is entered as the
  (a)(3) right to a lawyer before and during questioning.
- `showsWarnings`: the warning form was treated as part of the written
  statement (a trial court finding the CCA upheld).
- `custody`: under arrest, at the station. `takenBy := .otherState`; § 8 (2001)
  comes too late to matter.
- Not computed: capital murder under the 1977 text (the capital murder block
  starts in 1994), sufficiency of the intent to rob, the voir dire points, and
  harm from the missing no-adverse-inference instruction.
- Not legal advice.
