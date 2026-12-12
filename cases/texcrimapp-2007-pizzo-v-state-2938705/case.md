# Pizzo v. State

- Court: Court of Criminal Appeals of Texas
- Docket: PD-1765-05 (235 S.W.3d 711)
- Decided: 26 September 2007
- CourtListener cluster: 2938705
- Block: `TxLaw.Rules.PE.SexualOffenses` (`separateOffenses`)

## Facts (from the opinion)

Pizzo was charged with indecency with a child by contact (§ 21.11(a)(1)),
alleged on or about 21 June 2001, by touching the genitals and breasts of A.S.,
a child younger than 17 and not his spouse. The evidence showed that on two
occasions he touched both her breasts and genitals. Over his unanimity
objection the charge let the jury convict if he touched "the genitals or
breasts".

## What the court decided

The Thirteenth Court of Appeals held the disjunctive charge stated two methods
of one offense (following *Kitchens*) and affirmed. The CCA reversed and
remanded for a harm analysis: touching each listed part is a separate offense.

> "Consequently, if a person touches the anus, breasts, and genitals of a child
> with the requisite intent during the same transaction, the person is
> criminally responsible for three separate offenses."

Results checked:

1. Touching the breast and touching the genitals are separate offenses.
2. Rejected: they are alternative methods of one offense.
3. The same for the anus, as the opinion states.

## Formalization notes

- Governing date: the offense, 21 June 2001.
- Each touching is `.contact <part> .hand false`: the opinion says Pizzo
  touched her; that the touching was with the hand is assumed (the rule for two
  contacts depends only on the part touched).
- `separateOffenses` records this very holding (its docstring cites *Pizzo*), so
  this is a regression test of the block, not an independent check of it.
- Jury unanimity and the harm analysis are not modelled.
- The other sampled record of this decision (cluster 1440995, the S.W.3d text)
  is covered by this case.

## Analysis

All three claims agree with the court but are reported stale: `separateOffenses`
is not a dated rule, and §§ 21.11 and 22.011/22.021 were amended after 21 June
2001 (H.B. 549 from 1 September 2001 among them). The opinion quotes the words
in force on the offense date, which also named anus, breast and genitals, so the
amendments do not appear to change this result.
