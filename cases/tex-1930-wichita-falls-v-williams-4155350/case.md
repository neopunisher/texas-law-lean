# City of Wichita Falls ex rel. L. E. Whitham & Co. v. Williams

- Court: Supreme Court of Texas
- Decided: 9 April 1930 (certified questions)
- CourtListener cluster: 4155350
- Block: `TxLaw.Rules.CN.BillOfRightsAndProperty` (`debtMaySecureHomestead`)

## Facts (from the opinion)

Wichita Falls, a home rule city, had adopted the Street Improvement Act. The
certified question was whether a special assessment for street improvements
against a homestead is within "taxes" in the exception of art. XVI, § 50. The
city asked the Court to overrule *Higgins v. Bordages*.

## What the court decided

It is not; the homestead is not subject to special assessments.

> "the homestead is not subject to special assessments, and that these assessments are not taxes within the meaning of Section 50, Article 16, of the Constitution."

Results checked:

1. No lien for a street paving assessment may stand against the homestead.
2. Rejected (the city's reading): the assessment reaches the homestead.

## Formalization notes

- Governing date: the decision day stands in; the opinion excerpt gives no
  assessment date, and the answer is the same at any date in the period.
- The debt is `specialAssessment`, a fact (a street improvement assessment).
- The owner is taken to hold the homestead as a family (`family := true`); the
  single adult was not protected until 1973.
- The block's `DebtKind.specialAssessment` was written from this case, so this
  is a regression test of the block, not an independent one.

Not legal advice.
