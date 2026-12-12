# Joseph v. State

- Court: Court of Criminal Appeals of Texas, PD-1111-08 (309 S.W.3d 20)
- Decided: 24 February 2010
- CourtListener cluster: 2943865
- Block: `TxLaw.Rules.CR.StatementsAndSuppression`

## Facts (from the opinion)

On 6 December 2004 Joseph was arrested and interviewed at a San Antonio police
station for about six hours; the interview was recorded on DVD. The detective
read him a warning card (silence, use against him, a lawyer before and during
questioning, an appointed lawyer, the right to stop at any time) and Joseph
signed it in the margin. The trial court found he was warned "prior to the
statement but during the recording". He gave no written or spoken express
waiver; he answered the detective's questions.

## What the court decided

Affirmed. A waiver need not be express; on the totality of the circumstances
Joseph knowingly, intelligently and voluntarily waived his rights, and the
recorded statement was admissible under art. 38.22 and *Miranda*.

> "We agree with the court of appeals that the totality of the circumstances indicates that Appellant knowingly, intelligently, and voluntarily waived his Miranda rights."

Results checked:

1. The recorded statement was admissible with no express waiver.

## Formalization notes

- Governing date: the interview, 6 December 2004.
- `answeredAfterWarnings := true`, `expresslyWaived := false`: the facts of the
  interview. The block infers that waiver may follow from these; `Joseph` is the
  case its docstring cites for that, so this is partly a test that the block
  states its own source correctly.
- The warning card carries all of § 2(a); `Warnings.full`.
- The DVD was shortened by agreement (redactions, dead time); treated as
  unaltered.
