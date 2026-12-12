# Ex parte Jones

- Court: Court of Criminal Appeals of Texas
- Docket: 52590
- Decided: 20 October 1976 (542 S.W.2d 179)
- CourtListener cluster: 1761027
- Blocks: `TxLaw.Rules.CR.PleasAndWaivers`, `TxLaw.Rules.CR.HabeasCorpus`

## Facts (from the opinion)

Jones had four indictments for robbery by assault. On 27 August 1973 a jury
convicted him in one (25 years); he then pleaded guilty to the other three (25
years each). He appealed all four. Three were affirmed on 4 February 1976; the
fourth was reversed for a defective indictment. He then applied under art. 11.07
to set aside the three affirmed convictions on the same defect (the indictments
did not allege an owner). Nothing shows he had ever objected to the indictments.

## What the court held

Relief granted: the indictments were fundamentally defective, such a defect may
be raised by post-conviction habeas corpus, and the three convictions were set
aside and the indictments dismissed. The dissent would have held that he had to
except to or move to quash the indictment.

> "it is well settled that fundamentally defective indictments may be challenged
> by way of post-conviction writs of habeas corpus"

Results checked:

1. The unobjected defect of substance is not forfeited.
2. Rejected: the dissent's view that silence lost the complaint.
3. The application is one the Court of Criminal Appeals could decide (not
   dismissed for article, finality, confinement or as subsequent).

## Formalization notes

- `defect := .missingElement`: that the owner allegation was a necessary one is
  the court's (and earlier cases') conclusion, which no block computes. The
  claim tested is only what follows for forfeiture once an element is missing.
- Indictment day not given; 1 January 1973 stands in. Any day before 1 December
  1985 gives the same result under art. 1.14(b).
- The habeas filing day is not given; 1 June 1976 stands in (after the
  affirmance). Custody is assumed (three 25-year sentences, 1973).
- `ground := .jurisdiction` is how a void indictment was then treated. The third
  claim does not depend on it (`dismisses` is false for a merits or a
  not-cognizable result alike), and no claim is made that the block itself finds
  the ground cognizable.
