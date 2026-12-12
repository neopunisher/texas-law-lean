# Ex parte Sadberry

- Court: Court of Criminal Appeals of Texas (en banc), No. 71761
- Decided: 3 November 1993 (864 S.W.2d 541)
- CourtListener cluster: 2428868
- Block: `TxLaw.Rules.CR.HabeasCorpus`

## Facts (from the opinion)

Sadberry pleaded guilty to delivery of cocaine and got thirty years; no appeal.
By art. 11.07 application he complained that he never signed a written jury
waiver as art. 1.13 requires. He had waived a jury orally in open court. He did
not claim that he wanted a jury or did not agree to waive it.

## What the court decided

Relief denied: where the applicant does not claim harm and the record shows he
agreed to the waiver, the missing signature will not be heard on habeas corpus
(*Ex parte Felton* overruled to that extent).

> "the writ was not intended to provide for relief for such noncompliance where the record is otherwise clear"

## Formalization notes

- Governing date: the application; not given, 1 January 1992 stands in.
- `ground := .constitutional`, the reading most favourable to the applicant (the
  dissent's: the writing is part of the jury right). Entering `statutoryOnly`
  would put the court's conclusion into the facts and was not done.
  `couldHaveAppealed := true`: the waiver form is part of the trial record and
  the court notes the point may be raised first on direct appeal.
- The block therefore reaches the court's result by the forfeiture rule
  (*Townsend*, 2004), not by Sadberry's harm requirement. With
  `couldHaveAppealed := false` and this ground it would say `merits`: the block
  has no field for "no constitutional violation or harm is claimed" short of
  classifying the ground.
