# Romero v. State

- Court: Court of Appeals of Texas, Fifth District (Dallas)
- Docket: 05-13-01586-CR
- Decided: 17 April 2015
- CourtListener cluster: 4279156
- Blocks: `TxLaw.Rules.CR.JuryChargeAndPunishment`,
  `TxLaw.Rules.PE.CulpabilityAndParties`

CourtListener lists this cluster under the Supreme Court of Texas ("tex"),
filed 17 September 2015. The document is in fact Romero's own filing in the
Court of Criminal Appeals, with the Dallas court's opinion attached. The
opinion attached is what is formalized here, from the OCR text.

## Facts (from the opinion)

Romero was convicted of intentionally or knowingly causing serious bodily
injury to a child (offense 9 September 2001). The definition of "intentionally"
spoke of a desire "to engage in the conduct or cause the result". The
application paragraphs required that she "knowingly or intentionally cause
serious bodily injury". Nobody objected. The State agreed the definition should
not have included the conduct phrase.

## What the court held

No egregious harm; judgment affirmed as modified.

> "Romero has not shown that the error resulted in egregious harm"

Results checked:

1. The unobjected error, confined to the abstract definition, does not reverse.
2. A definition of intent as to the nature of conduct does not belong in the
   charge for this result offense.
3. A definition of intent as to the result does.

## Formalization notes

- `abstractOnly := true`: the extra words are in the definitions; the
  application paragraphs ask only about causing serious bodily injury.
- `offenseElements := [.result]`: injury to a child is charged here as a result
  of conduct. Claims 2 and 3 rest on the State's concession and on the opinion
  treating the definition as error; the court did not discuss the point at
  length.
- The block treats an unobjected abstract-only error as never reversible. The
  Dallas court reached its result by going through all four *Almanza* factors.
  The two agree here.
- The trial year, 2013, is taken from the appellate docket number; the day is
  not given and does not matter.
- Not modelled: sufficiency of the evidence, the deadly-weapon finding, the
  modification of the judgment.
- Governing date: the offense, 9 September 2001.

Not legal advice.
