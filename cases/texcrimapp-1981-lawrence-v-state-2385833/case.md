# Lawrence v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 9 December 1981
- CourtListener cluster: 2385833
- Block: `TxLaw.Rules.CR.PleasAndWaivers`

## Facts (from the opinion)

Robbery, tried to the court on a plea of nolo contendere; five years. The
prosecutor never signed the jury waiver agreement. The prosecutor later swore
that he had meant to sign. The defendant raised the point on direct appeal.

## What the court decided

Reversed and remanded: art. 1.13 requires the State's consent in writing, signed
and filed before the plea, and on direct appeal the lack of it is reversible.

> "The absence of a written consent signed by the State was held in Thompson to constitute reversible error."

## Formalization notes

- Governing date: the plea. Not given; 1 January 1980 stands in (any day before
  9 December 1981 gives the same result).
- A plea of nolo contendere is `pleadingGuilty := true`.
- `stateSigned := false` and `stateFiledBeforePlea := false`: no signed consent
  existed to be filed. `stateAgreed` keeps its default `true`: the State went to
  trial without a jury and said it had meant to sign.
- The block's `waiverReversed` docstring rests partly on this opinion, so the
  agreement is not independent evidence for the rule; it does check the wiring.
- The speedy-trial ground in the footnote is not modelled.
