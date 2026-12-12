# Smith v. State

- Court: Court of Criminal Appeals of Texas
- Docket: 51370, 51371
- Decided: 16 February 1977 (547 S.W.2d 6); rehearing denied
- CourtListener cluster: 2438705
- Block: `TxLaw.Rules.CR.StatementsAndSuppression` (voluntariness, former art. 38.22)

## Facts (from the opinion): Louis Albert Smith

Held in the New Orleans House of Detention on a Texas robbery charge, he signed
written statements for F.B.I. agents on 5 and 6 June 1973. He testified that New
Orleans police beat and threatened him before each, and that the agents promised
a probated federal sentence and federal custody. The agents could not deny what
happened upstairs; no New Orleans officer testified.

## What the court held

The coercion was not rebutted, so the confession was inadmissible as a matter of
law; Louis Smith's conviction reversed. Donald Smith's confession was properly
admitted (the State contradicted his account, and there was a break in the
stream of events).

> "Louis Smith’s contention must be sustained because his allegations of
> coercion were not rebutted by the State."

Results checked:

1. Louis Smith's confession was involuntary.
2. It was inadmissible.

## Formalization notes

- Governing date: the first statement, 5 June 1973.
- `forceOrThreat := true` and `promise := .specificLeniency`: from testimony the
  court held must be taken as true because nothing contradicted it. The burden
  rule that produces those facts is not modelled.
- Donald Smith's confession is not tested: it turns on attenuation of earlier
  coercion ("a significant break in the stream of events"), which the block does
  not compute, and on warnings the opinion does not describe.
