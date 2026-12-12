# Ex parte Sledge

- Court: Court of Criminal Appeals of Texas, No. AP-76,947; Price, J., for the Court; Alcala, J. (joined by Cochran, J.), and Johnson, J., dissenting
- Decided: 16 January 2013
- CourtListener cluster: 2948791
- Block: `TxLaw.Rules.CR.HabeasCorpus`

## Facts (from the opinion)

Sledge pleaded to sexual assault of a child and was placed on deferred
adjudication. He was later adjudicated and sentenced to five years. No appeal
was taken. He filed an initial art. 11.07 application claiming insufficient
evidence; it was denied without written order on 28 March 2012. In this second
application he alleges that the trial court had no jurisdiction to adjudicate
him, because the capias issued three days after the supervision period expired.
He says he did not discover that until about 7 June 2012. He alleges no new law
and does not argue innocence.

## What the court held

The application is subsequent and meets no exception of § 4(a). It was
dismissed, although a jurisdiction claim raised in a first application would
have been reached:

> "Because the statute plainly admits of no jurisdictional exception, we have no call to resort to extra-textual considerations."

Results checked:

1. The subsequent application is barred (dismissed as an abuse of the writ).
2. The dissent's result, reaching the merits because the judgment is void, is
   not the law.
3. The same claim in a first application would be considered on the merits.

## Formalization notes

- Dates: the filing dates of the two applications are not given. 1 January 2012
  stands in for the initial one (it was denied on 28 March 2012) and 1 July 2012
  for this one (after 7 June 2012, before 16 January 2013).
- The initial application attacked the conviction; "denied without written
  order" is a decision on the merits of all its claims (`.merits`).
- `legalBasis := none`: he alleged no new law.
- `factAscertainable`: the capias is in the court's own records, so it is entered
  as ascertainable before the initial application (the stand-in filing day). This
  field carries the court's finding that he showed no reasonable diligence; the
  block does not compute diligence. With `some (date 2012 6 7)`, his own account,
  the block would not bar the application.
- `pleadsViolation := false`, `pleadsInnocence := false`: he pleaded neither.
  The dissent's theory (no one could have "found" him guilty once jurisdiction
  lapsed) is not a pleading of facts and is not encoded.
- `ground := .jurisdiction`. What the claims test is that this ground is no
  fourth exception.
- Not modelled: that the capias was in fact late (*Langston*), deferred
  adjudication revocation procedure, and the underlying § 22.011 offense, which
  was not at issue.

Not legal advice.

## Report

All three claims hold, marked stale: art. 11.07 was amended on 1 September 2023
(S.B. 1516) and the block reads today's text.
