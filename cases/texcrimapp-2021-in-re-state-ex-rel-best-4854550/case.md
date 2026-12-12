# In re State of Texas ex rel. Best

- Court: Court of Criminal Appeals of Texas
- Docket: WR-89,923-01, WR-89,923-02
- Decided: 3 February 2021
- CourtListener cluster: 4854550
- Block: `TxLaw.Rules.CR.AppealsArrestAndStrikes` (art. 44.01(a))

## Facts (from the opinion)

In capital and related prosecutions from a July 2017 shooting, the State sent
biological evidence to the DPS laboratory under art. 38.43. The testing might
use up some samples. In March 2019 the district court signed an order that any
such DNA testing be recorded by audio and video, and that the district attorney
submit a plan for doing so. The district attorney sought mandamus and
prohibition.

## What the court held

The order exceeded the trial court's authority; relief was granted
conditionally. The State had no other remedy:

> "Relator has no ability to take an interlocutory appeal from the trial court’s
> order in this matter pursuant to Article 44.01 of the Texas Code of Criminal
> Procedure."

## Formalization notes

- `kind := .ordersDiscovery`: the court treats the order as one in discovery
  matters. It is not an order under Chapter 64 (post-conviction DNA testing):
  this was pretrial testing under art. 38.43. `.otherRuling` gives the same
  answer and is claimed too.
- `signedInWriting := true` (the court "signed an order").
- Date: March 2019, day not given; 1 March stands in. No notice of appeal was
  filed; `filed` is a placeholder that (a)(1)-(4) and (6) do not read.
- The claim tests only that such an order is outside the list in (a). Not
  modelled: mandamus, prohibition and art. 38.43.

Not legal advice.
