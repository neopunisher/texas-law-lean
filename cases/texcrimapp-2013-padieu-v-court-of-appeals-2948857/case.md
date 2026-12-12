# Padieu v. Court of Appeals of Texas, Fifth District

- Court: Court of Criminal Appeals of Texas
- Docket: AP-76,727
- Decided: 9 January 2013
- CourtListener cluster: 2948857
- Block: `TxLaw.Rules.CR.HabeasCorpus`

## Facts (from the opinion)

Padieu asked the Fifth Court of Appeals for mandamus to make a district judge
hear his motion for the loan of the trial record, which he wanted in order to
prepare an art. 11.07 application. No art. 11.07 application was pending. The
court of appeals dismissed for want of jurisdiction because the records were
for a habeas application (July 2011).

## What the court decided

The court of appeals had jurisdiction. "when there is no pending application for
habeas corpus filed under Article 11.07 of the Code of Criminal Procedure, the
appellate court is not without jurisdiction to rule on mandamus petitions"
relating to such a motion. Mandamus conditionally granted.

Results checked:

1. The court of appeals may hear the mandamus.
2. Rejected (court of appeals): it has no jurisdiction.

## Formalization notes

- The one fact is that no art. 11.07 application was pending.
- The block's `appealsCourtMayHearMandamus` was written from this opinion, so
  this checks that the block states the holding, not an independent
  prediction. It takes no filing day, so the checker reads today's text and
  marks the claims stale if art. 11.07 was amended since; the rule is case law.
- Not legal advice.
