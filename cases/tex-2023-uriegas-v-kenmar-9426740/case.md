# Uriegas v. Kenmar Residential HCS Services, Inc.

- Court: Supreme Court of Texas (per curiam)
- Docket: 22-0317
- Decided: 15 September 2023
- CourtListener cluster: 9426740
- Block: `TxLaw.Rules.CP.CommonClaims` (§ 74.351)

## Facts (from the opinion)

Brandon Uriegas, a nonverbal adult with severe intellectual disabilities and
osteoporosis, lived in a residential care facility managed by Kenmar. In
September 2018 he fell in the shower and again the next day; two days after the
first fall he was found to have a fractured hip and femur. His guardian sued
for negligent supervision and failure to seek treatment. He served the report of
a registered nurse, Hildebrandt. The trial court sustained Kenmar's objection
that she could not give a causation opinion, overruled the others and let him
supplement with a report by an orthopedic surgeon, Dr. Cascio. It then denied
the motion to dismiss. The court of appeals reversed: neither report fairly
summarized the standard of care and breach.

## What the court decided

The nurse was rightly held unqualified on causation (§ 74.351(r)(5)(C)). Read
together, the two reports give a fair summary of the standard of care and breach
for failure to monitor and evaluate after the falls. Reversed.

> "the trial court properly sustained Kenmar’s objection
> to Nurse Hildebrandt’s report because she was not qualified to opine on
> causation."

Results checked:

1. A registered nurse cannot give the causation opinion; an orthopedic surgeon
   can.
2. On the nurse's report alone, timely served and objected to, the court may
   grant one 30-day extension (the trial court did).

## Formalization notes

- Governing date: the filing of the suit, not given; after the September 2018
  falls. 3 June 2019 (filed), 1 July 2019 (answer), the report and objection
  dates and the decision date are stand-ins.
- **Not tested:** the main holding, that the two reports are a fair summary of
  the standard of care and breach. The block takes `statesStandard` and
  `statesBreach` as facts, so a claim that the motion should be denied would
  only repeat the court's conclusion.
- `defendantIs := .other`: Kenmar is a facility, neither dentist, podiatrist nor
  chiropractor, so only a physician may give causation.
