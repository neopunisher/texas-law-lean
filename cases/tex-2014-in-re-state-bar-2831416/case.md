# In re State Bar of Texas

- Court: Supreme Court of Texas (original mandamus)
- Docket: 13-0161
- Decided: 22 August 2014
- CourtListener cluster: 2831416
- Block: `TxLaw.Rules.CR.PleasAndWaivers`

## Facts (from the opinion)

A man acquitted of aggravated robbery (17 June 2011) obtained an expunction of
the records. The Commission for Lawyer Discipline wanted them to discipline the
prosecutor. The acquitted man consented and filed a brief supporting the
Commission; the district court still refused access.

## What the court decided

Writ conditionally granted. Among the reasons, the acquitted man may waive his
expunction rights (citing art. 1.14(a) through *In re Expunction of Jones*).

> "we conclude that he has the right to voluntarily waive his expunction rights for this purpose."

## Formalization notes

- The right is statutory (art. 55.01): `Right.otherStatutory`, whose docstring
  names expunction. The charge was a felony. Date: the decision.
- A thin test: `mayWaive` answers `true` for any right but a jury.
- Not modelled: ch. 55A expunction itself and the court's other reasons.
