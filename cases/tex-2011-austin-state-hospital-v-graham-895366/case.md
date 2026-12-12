# Austin State Hospital v. Graham

- Court: Supreme Court of Texas (per curiam), No. 10-0674
- Decided: 26 August 2011
- CourtListener cluster: 895366
- Blocks: `TxLaw.Rules.CP.AppellateJurisdiction`, `TxLaw.Rules.CP.CommonClaims`

## Facts (from the opinion)

Graham sued Austin State Hospital, a governmental unit, and two of its
employees, Drs. Nuzhath and Lindfors, on health care liability claims. The
Hospital moved to dismiss the claims against the Doctors under § 101.106(e);
the Doctors also moved to dismiss under § 101.106(a) and (e). Graham then
nonsuited the Hospital. The trial court denied the Doctors' motions and did
not rule on the Hospital's. The court of appeals dismissed the Doctors'
appeal: a motion to dismiss is neither the summary-judgment motion of
§ 51.014(a)(5) nor the plea to the jurisdiction of (a)(8).

## What the court held

Reversed and remanded. An appeal under (a)(5) does not depend on the
procedural vehicle:

> "we hold that an appeal may be taken from orders denying an assertion of immunity"

It did not decide whether (a)(8) also applies. It also rejected the effect
claimed for the nonsuit:

> "The Doctors were therefore entitled to “immediate” dismissal"

## Formalization notes

- Governing date: the trial court's order. Its date is not in the opinion; 1
  June 2009 and a filing date of 1 January 2008 are placeholders (the court of
  appeals decided in 2010). No claim turns on the exact day.
- `movant := .publicServant`, `grounds.individualImmunity := true`: the
  Doctors' § 101.106(e) motion; the block's `individualImmunity` field names
  § 101.106.
- `motion := .dismissal`, not `.summaryJudgment`: the block reaches (a)(5) by
  what the motion argued.
- Election of remedies: `sued := .bothAtOnce`, `unitMovedToDismiss := true`,
  a health care liability tort (`theory := .commonLawTort`, the default). The
  block has no field for a nonsuit of the unit; the court held it changes
  nothing.
- Not modelled: the trial court's failure to rule on the Hospital's motion.

The three jurisdiction claims are reported stale only because the block takes
its dates from the facts, not from a `Day` argument; § 51.014(a)(5) as read
here applies to orders signed from 1989. Not legal advice.
