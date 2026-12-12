# Williams v. State

- Court: Court of Criminal Appeals of Texas (en banc)
- Docket: No. 53528
- Decided: 24 May 1978 (566 S.W.2d 919)
- CourtListener cluster: 1797520
- Block: `TxLaw.Rules.CR.StatementsAndSuppression`

## Facts (from the opinion)

Williams's wife was found dead. On 11 December 1974, on a murder warrant, he
surrendered at the sheriff's office in Galveston with his lawyer, who told the
deputies he did not want Williams questioned without him. A Texas City
sergeant, Oliver, took custody at 11:55 a.m. and warned him; a magistrate gave
the art. 15.17 warnings at 12:50 p.m.; Oliver warned him again at 1:03 p.m.,
and he signed an acknowledgment. Questioned that afternoon, he signed a typed
statement at 7:05 p.m. with the constitutional warnings printed at its top.
Williams testified he asked for his lawyer and was grabbed and harassed; the
officers denied it. The trial court found he had been warned and that the
statement was free of threats, compulsion and promises.

## What the court decided

The statement was properly admitted: the lawyer's instruction did not stop the
client from later waiving his rights, and the evidence supported a finding of
waiver.

> "the appellant waived his right to remain silent and his right to have
> counsel present during questioning."

Results checked:

1. The written statement is admissible.
2. No bar applies to it.

## Formalization notes

- Governing date: the statement, 11 December 1974 (former art. 38.22, before
  29 August 1977), through `admissibleOn`.
- `invocation := .none`: the trial court's findings and Oliver's testimony, not
  appellant's. His lawyer's instruction to the deputies is not an invocation by
  the accused, and the block has no field for it; the court's holding is that it
  does not by itself bar a waiver.
- Waiver is not entered as `expresslyWaived` (the opinion says there was no
  explicit waiver). It follows in the block from his answering after the
  warnings (`answeredAfterWarnings`).
- `understood := true`: he read and signed the acknowledgment and appeared
  coherent (Oliver). `showsWaiver := false`: the opinion does not say the face
  showed a waiver; the pre-1977 written branch does not ask.
- `forceOrThreat := false`, no promise: the trial court's findings.
- The circumstantial-evidence charge and the hearsay point are not modelled.
  Four judges dissented on the right to counsel.
