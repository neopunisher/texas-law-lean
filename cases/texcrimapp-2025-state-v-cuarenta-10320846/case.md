# State v. Cuarenta

- Court: Court of Criminal Appeals of Texas
- Docket: PD-0205-24
- Decided: 22 January 2025
- CourtListener cluster: 10320846
- Block: `TxLaw.Rules.CR.AppealsArrestAndStrikes` (art. 44.01(b))

## Facts (from the opinion)

Cuarenta was ticketed for driving 82 in a 60 zone, a Class C misdemeanor. On
his appeal de novo the county court found him guilty, deferred the disposition
and placed him on probation for 180 days. The State appealed under art.
44.01(b), arguing the order was an illegal sentence because a holder of a
commercial driver's license cannot have deferred disposition.

## What the court held

A deferred disposition order is not a "sentence", so the court of appeals had
no jurisdiction. Reversed.

> "hold that an order of deferred disposition is not a “sentence” within the
> meaning of Article 44.01(b)."

## Formalization notes

- `SentenceComplaint.deferredOrder`: the thing appealed is an order of deferred
  disposition, which no one disputed. `mayAppealSentence` then does the work.
  Had the State's framing (`.punishmentNotAllowedByLaw`) been chosen the block
  would say yes, so the choice of value matters and follows what the order was,
  not what the State called it.
- The block's docstring and an example in it cite this case: a regression test.
- Date: the order's day is not stated; the court of appeals number
  (07-23-00339-CR) puts it in 2023, and 1 June 2023 stands in, with the notice
  taken as filed in time (timeliness was not at issue).
- Not modelled: art. 45A.301(2)(A) (formerly art. 45.051(f)(2)(A)).

Not legal advice.
