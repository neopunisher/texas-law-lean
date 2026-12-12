# Sanchez v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 11 March 1970
- CourtListener cluster: 1720264
- Block: `TxLaw.Rules.CR.StatementsAndSuppression`

## Facts (from the opinion)

Murder; death. Arrested on 3 May 1966 and accused of burglary and attempted
murder, Sanchez was warned by two justices of the peace and by a polygraph
operator, and on 4 May 1966 dictated and signed a written confession on a form
that printed the warnings. He declined a lawyer. His trial began on 10 April
1967. He offered no evidence that the confession was involuntary.

## What the court decided

Affirmed. The confession was admissible: he was repeatedly warned and waived
counsel, and being told he was accused of lesser offenses did not spoil it.

> "The repeated warnings and the evidence presented sustain the view"

## Formalization notes

- Governing date: the confession, 4 May 1966.
- `fromMagistrate := true`: the justices' warnings under art. 15.17.
- The complaint that he was not told he was suspected of murder, and the
  challenges to art. 1.14's notice, the jury selection and file access, have no
  field in any block and are not tested.
- `writing.showsWaiver` keeps its default; the pre-1977 bar does not ask it.

## Note on the block (does not change the result)

`mirandaViolated` is documented as "trials from 13 June 1966" (Johnson v. New
Jersey, which this opinion cites) but compares the **statement's** day. Sanchez
confessed before that day and was tried after it, so the function cannot reach
his trial. The warnings here satisfy it anyway.

## Block change since the analysis above (December 2026)

Two changes. From 1 January 1966 to 27 August 1967 the block now asks a written
confession for both the magistrate's warning and the taker's, so the warnings the
polygraph operator gave and the form printed are entered (silence, use against
him, a lawyer). And the trial day, 10 April 1967, is entered, so *Miranda* is
tested. The claim holds.
