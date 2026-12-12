# Ex parte Martinez

- Court: Court of Criminal Appeals of Texas
- Docket: WR-97,185-01
- Decided: 12 February 2026 (not designated for publication)
- CourtListener cluster: 10794311
- Block: `TxLaw.Rules.PE.CapitalMurder`

## Facts (from the opinion)

Ramiro Martinez was sixteen at the time of the offense. A jury convicted him of
capital murder and he was sentenced automatically to life without parole in
October 2011. The First Court of Appeals affirmed on 28 February 2013. He sought
habeas relief under *Miller v. Alabama*.

## What the court decided

Relief granted and the sentence reformed to life with parole: under the savings
clause of the 2013 amendment to Penal Code § 12.31, his appeal was still pending
when the new text took effect.

> "Relief is granted. The sentence in Cause No. 1256679-A in the 182nd District Court of Harris County is reformed to life with parole."

A concurrence raised, without deciding, whether art. I § 13 permits a mandatory
life sentence for a juvenile.

Results checked:

1. The sentence is "life", not "life without parole".
2. Rejected: the automatic life without parole the trial court imposed.

## Formalization notes

- Governing date: the offense. The opinion gives no date; 1 October 2009 stands
  in (sixteen then and eighteen at the October 2011 conviction). Any date from 1
  September 2005 gives the same result.
- `actorAge := 16`. `deaths` is left empty: the sentence rule does not read it,
  and the opinion gives no facts about the killing. The block's grade outputs in
  the report are therefore meaningless for this case.
- The art. I § 13 question the concurrence raises was not decided, so nothing is
  claimed under `TxLaw.Rules.CN.BillOfRightsAndProperty` (the case was sampled
  under that section).
- The Eighth Amendment is not modelled.
- Not legal advice.
