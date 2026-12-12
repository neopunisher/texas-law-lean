# Sharp v. State

- Court: Court of Criminal Appeals of Texas (en banc)
- Docket: 69301
- Decided: 9 April 1986 (707 S.W.2d 611)
- CourtListener cluster: 2458281
- Block: `TxLaw.Rules.CR.JurySizeAndPeremptoryChallenges`

## Facts (from the opinion)

Capital murder committed in June 1982; sentenced to death. The case was
transferred to Crockett County on 7 March 1983 and tried there. During jury
selection, when only the alternate jurors remained to be chosen, the court told
the defendant he had four peremptory challenges left (of his ordinary ones) and
gave no additional challenges for alternates under art. 35.15(d).

## What the court held

The trial court was wrong to let the defendant's remaining ordinary challenges
be used on alternates, but the error gave him more strikes than he was due and
showed no harm. Affirmed.

> "We concede that the trial court erred in the number of strikes allowed in selecting alternate jurors but fail to see how appellant sustained any harm by receiving more peremptory strikes than he should have."

Results checked:

1. With alternates to be impaneled, the defendant has one (one or two
   alternates) or two (three or four) additional challenges.
2. Rejected (trial court): four ordinary challenges usable against alternates.

## Formalization notes

- Governing date: the venue transfer, 7 March 1983, the latest dated step
  before jury selection; the selection dates are not given.
- The number of alternates is not given (the opinion says "alternate jurors",
  so at least two). Both lawful brackets are checked: two and four.
- `atRegular := 11`, `atAlternate := 4`: fifteen ordinary challenges with four
  left when the alternates were reached.
- Harm analysis is not modelled.

## Analysis

The block agrees: extra challenges are one or two, and only they reach
alternates. The claims are stale because art. 35.15 was amended in 1983 (and
1991) after this trial step; the opinion quotes subsection (d) in the same
words as today's.
