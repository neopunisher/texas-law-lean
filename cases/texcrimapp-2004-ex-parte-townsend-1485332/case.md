# Ex parte Townsend

- Court: Court of Criminal Appeals of Texas
- Docket: 74,764 (137 S.W.3d 79)
- Decided: 16 June 2004
- CourtListener cluster: 1485332
- Block: `TxLaw.Rules.CR.HabeasCorpus`

## Facts (from the opinion)

In 1990 Townsend pleaded guilty to possession of cocaine and was sentenced to
ten years. He completed boot camp and was placed on probation. In February 1992
he was convicted of murder and sentenced to sixty years, and the same day his
probation was revoked, with an order in that judgment stacking the ten years on
the sixty. He did not appeal. In an art. 11.07 application, the first in the
cocaine case, he claimed the stacking order punished him twice because he had
begun the sentence in boot camp.

## What the court decided

Relief denied. A claim that could have been raised on appeal is forfeited, even
a constitutional one; *Ex parte Barley* is overruled so far as it allowed a
stacking claim to be first raised on habeas.

> "Even a constitutional claim is forfeited if the applicant had the
> opportunity to raise the issue on appeal."

Results checked:

1. The ground is not cognizable on habeas corpus.
2. Rejected: the ground is open to a decision on the merits (*Barley*, and the
   dissent).

## Formalization notes

- The opinion does not give the day the application was filed. A day in 2003
  stands in; for a first application and a constitutional ground the block gives
  the same answer for any day after the 1992 revocation on which he was in
  custody.
- `ground := .constitutional` (double punishment).
- `couldHaveAppealed := true`: the order was part of the judgment revoking
  probation, so the record of an appeal would have shown it. The court says
  nothing prevented him from raising it there.
- The block's `cognizable` cites this case as its authority, so the check is
  that the block reproduces its source on its facts.
- Art. 42.08 and the merits of the double-punishment claim are not modelled.
