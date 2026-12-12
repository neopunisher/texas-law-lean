# American Tobacco Co. v. Grinnell

- Court: Supreme Court of Texas
- Docket: 94-1227
- Decided: 20 June 1997; CourtListener gives 2 October 1997 (951 S.W.2d 420)
- CourtListener cluster: 2382064
- Block: `TxLaw.Rules.BC.SalesDepositAndLimitations`

## Facts (from the opinion)

Grinnell began smoking American Tobacco's cigarettes in 1952, at nineteen,
smoked for about thirty-three years, was diagnosed with lung cancer in July
1985, and "shortly thereafter" filed suit. His family's claims include breach
of implied warranty.

## What the court decided

The implied warranty claims run from the date of each sale, not from the
diagnosis. Those about the addictive quality of cigarettes that arose within
four years before suit are not barred and were remanded.

> "The four-year statute of limitations on implied warranties began to run at
> the time of delivery, not when Grinnell discovered he had cancer."

Results checked:

1. A claim on a sale within four years before suit is timely.
2. A claim on the 1952 sales is barred.
3. Rejected: the claim accrued when Grinnell discovered his cancer.

## Formalization notes

- Governing date: the suit; August 1985 is assumed for "shortly thereafter".
- Months are `year * 12 + (month - 1)`. Sales are represented by one in 1952,
  one in 1984, and the two at the four-year boundary (the opinion lists no
  individual sales).
- `explicitFuturePerformance := false`: implied warranties (Safeway v.
  Certainteed, which the court follows).
- Not modelled: common knowledge, preemption, the other claims.

Not legal advice.
