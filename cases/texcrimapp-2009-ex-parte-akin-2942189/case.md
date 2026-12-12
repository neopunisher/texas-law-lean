# Ex parte Akin

- Court: Court of Criminal Appeals of Texas
- Docket: AP-76,128
- Decided: 8 April 2009 (not designated for publication)
- CourtListener cluster: 2942189
- Block: `TxLaw.Rules.CR.HabeasCorpus`

## Facts (from the opinion)

Akin was convicted of possession of a controlled substance and sentenced to
80 years. The Seventh Court of Appeals affirmed (9 December 2005, pet. ref'd).
An earlier habeas application "sought and obtained an out-of-time Petition for
Discretionary Review". In this art. 11.07 application he said, among other
things, that trial counsel never passed on a 40-year plea offer. The trial
court found that the claim could have been raised in the earlier application
and was barred by art. 11.07 § 4.

## What the court decided

No § 4 bar. The earlier writ "was not a challenge to the conviction invoking
the procedural bar of Article 11.07 §4." Counsel's failure was deficient and
prejudicial; relief granted and the judgment vacated.

Results checked:

1. The ground is open to a decision on the merits.
2. Rejected (trial court): the application is barred by § 4.

## Formalization notes

- The opinion gives no filing dates. The earlier application is placed on
  1 June 2006 and this one on 1 January 2008. Any dates after 1 September 1995
  in that order give the same result.
- The earlier application: `attacks := .outOfTimeAppeal`. `result := .merits`
  (it was granted), so the bar turns only on what it attacked.
- The trial court's finding that the claim could have been raised before is
  entered as no new factual or legal basis (`factAscertainable := none`), so a
  block that counted the earlier writ would bar the ground.
- The merits of the ineffective-assistance claim are not modelled.
- Not legal advice.
