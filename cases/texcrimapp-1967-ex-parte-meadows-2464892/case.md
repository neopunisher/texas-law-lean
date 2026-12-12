# Ex parte Meadows

- Court: Court of Criminal Appeals of Texas
- Docket: 40314
- Decided: 19 July 1967, rehearing denied 11 October 1967 (418 S.W.2d 666)
- CourtListener cluster: 2464892
- Block: `TxLaw.Rules.CR.HabeasCorpus`

## Facts (from the opinion)

Meadows, an inmate of the Department of Corrections, was convicted of robbery in
Tyler County on a plea of guilty before a jury (24 March 1959) and assessed 50
years. His only ground: appointed counsel had not signed the written waiver of
the ten days to prepare for trial that art. 494, C.C.P. (1925, as amended) gave.
He was tried the day counsel was appointed. The trial court certified that no
waiver was filed but that no harm or unfairness was shown.

## What the court held

Relief denied. A violation of a statute that did not take away a fair trial or a
constitutional right is not a ground for habeas corpus; the earlier cases that
held otherwise for art. 494 (*Austin*, *Dowden*, *Brown*, *Cooper*) were
overruled.

> "To grant post conviction relief to petitioner because of the violation of a
> statute which violation did not deprive him of a fair trial or a
> constitutional right would be to rely upon our previous errors to justify
> another."

Results checked:

1. The ground is not cognizable (denied, not dismissed).
2. Rejected: the overruled reading that the ground may be decided for the
   applicant on habeas.

## Formalization notes

- Filing day not given; 1 January 1967 stands in. Any day before 1 September
  1995 gives the same result (no § 4 bar; confinement means custody).
- `ground := .statutoryOnly`: what Meadows pleaded is a breach of a statute's
  waiver requirement. The court's finding that it took away no constitutional
  right is part of that classification; the block takes the classification as
  input and computes only that such a ground is not cognizable.
- `appealOpen := false`: a 1959 conviction with no appeal mentioned.
- The second reason (the 1957 text did not require a written waiver) is about
  art. 494, which no block models.
