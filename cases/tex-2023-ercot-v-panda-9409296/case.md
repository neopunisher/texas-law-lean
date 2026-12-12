# CPS Energy v. ERCOT; ERCOT v. Panda Power Generation Infrastructure Fund

- Court: Supreme Court of Texas
- Docket: 22-0056, 22-0196
- Decided: 23 June 2023
- CourtListener cluster: 9409296
- Block: `TxLaw.Rules.CP.AppellateJurisdiction`

## Facts (from the opinion)

ERCOT is a membership-based nonprofit corporation certified by the Public
Utility Commission, under the Utilities Code, as the independent system
operator of the Texas power region. CPS Energy sued it over short payments
after Winter Storm Uri (February 2021); Panda sued it over its capacity
forecasts. In each suit ERCOT filed a plea to the jurisdiction (exclusive PUC
jurisdiction; in Panda also, and in CPS also, sovereign immunity), the trial
court denied it, and ERCOT appealed under § 51.014(a)(8). In the Panda appeal
the Dallas Court of Appeals held in 2018 that ERCOT is not a governmental unit
and dismissed the interlocutory appeal; the San Antonio Court of Appeals in the
CPS appeal held that it is one.

## What the court held

ERCOT is a governmental unit entitled to the interlocutory appeal; the PUC has
exclusive jurisdiction over the claims; ERCOT has sovereign immunity.

> "it is a “governmental unit” entitled to take an interlocutory appeal from the denial of a plea to the jurisdiction."

## Formalization notes

- Governing date: the day each order denying a plea was signed. The opinion
  gives neither filing nor signing days; CPS is put in 2021 (the storm) and
  Panda's denial in 2017-2018 (before the 2018 court of appeals decision). Any
  day since 20 June 1997 gives the same result for (a)(8).
- `movant := .ercot` is the party's identity. The block's
  `Movant.isGovernmentalUnit` lists `.ercot` as a governmental unit on the
  strength of this very decision, so this is a consistency check of the block,
  not an independent test of the § 101.001(3) definition.
- Grounds: what the pleas argued (`agencyFirst`, `governmentalImmunity`).
- The merits (exclusive jurisdiction, sovereign immunity) are not modelled.
- Results checked: each denial is appealable under (a)(8); the Dallas court's
  contrary result is rejected.

Not legal advice.
