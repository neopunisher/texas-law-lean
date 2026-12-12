# Bartlett v. State

- Court: Court of Criminal Appeals of Texas
- Docket: PD-1461-07
- Decided: 26 November 2008 (270 S.W.3d 147)
- CourtListener cluster: 1590521
- Blocks: `TxLaw.Rules.CR.JuryChargeAndPunishment`

## Facts (from the opinion)

A state trooper stopped Bartlett for speeding on 7 August 2005 in Aransas
County and asked him to take a breath test. He refused to take it without
counsel and was arrested for DWI. The refusal was admitted in evidence under
Transportation Code § 724.061. Over his objection, the guilt-phase charge told
the jury about the refusal: the State asked it to infer consciousness of guilt,
the defense asked it not to, and the refusal, "if proven", could be considered
with the other facts. He was convicted of felony DWI.

## What the court decided

The court of appeals held the instruction was not an impermissible comment on
the weight of the evidence. The Court of Criminal Appeals reversed: a charge may
single out an item of evidence only in three situations (the law gives it a
certain weight or a limited purpose; the law makes it a predicate fact; its
admissibility depends on a fact the jury decides), and a refusal is none of
them. The instruction was therefore error.

> "We hold that evidence of the refusal to take a breath test falls into none
> of the above three categories."

Results checked:

1. The instruction singling out the refusal is forbidden by art. 36.14.
2. Rejected (court of appeals): the instruction is not a forbidden comment.

## Formalization notes

- Governing date: the trial followed the offense of 7 August 2005; art. 36.14
  words on comment on the evidence are unchanged in that period.
- `singlesOutEvidence := true`: the quoted instruction is about one item of
  evidence, the refusal. That it does so is not disputed; what was disputed is
  whether an instruction worded as leaving the jury free is still a comment.
- The other `Paragraph` flags are left false. The instruction assumes no fact
  ("if proven") and summarizes no testimony.
- **Limit of this test.** The block forbids any paragraph that singles out
  evidence and has no field for the three situations in which the court says
  singling out is allowed (an art. 38.14 accomplice instruction, a statutory
  presumption, an art. 38.23 or 38.22 § 6 instruction). This case falls in none
  of them, so the block and the court agree. For an accomplice or art. 38.23
  instruction the block would still answer "forbidden" (a gap, not tested here).
- The harm analysis on remand is not modelled. The Transportation Code
  admission of the refusal is not at issue.

## Update: block revised

`Paragraph` now has `lawSinglesItOut` for the three situations where singling out is allowed, so the limit noted above is closed.
