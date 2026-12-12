# City of Magnolia 4A Economic Development Corp. v. Smedley

- Court: Supreme Court of Texas (per curiam), 533 S.W.3d 297
- Decided: 27 October 2017
- CourtListener cluster: 5449394
- Block: `TxLaw.Rules.CP.AppellateJurisdiction`

## Facts (from the opinion)

Smedley sued two municipal development corporations, among others, over water
impounded on his land by a hiking path. The corporations are governmental
units. In May 2015 they filed a Rule 91a motion to dismiss and plea to the
jurisdiction; on 15 June 2015 it was granted in part and denied in part. They
then moved for summary judgment on immunity and redressability, with new
evidence; it was denied on 27 July 2015. They filed notice of appeal on 3
August. The court of appeals held the second motion was a motion to reconsider
and dismissed the appeal as late.

## What the court held

Reversed in part and remanded. Both motions

> "constitute “pleas to the jurisdiction” for interlocutory-appeal purposes"

and the second was distinct, with its own 20 days, so the appeal was timely.

## Formalization notes

- Governing date: the denial of the second motion, 27 July 2015. The filing
  date of the suit (1 January 2014) is a placeholder; (a)(8) does not turn on it.
- `movant := .municipalDevelopmentCorporation`;
  `grounds.governmentalImmunity` and `justiciability` (redressability).
- **The holding on timeliness is not modelled**: no block computes the 20 days
  of Tex. R. App. P. 26.1(b), or whether a later motion is a mere motion to
  reconsider. So the reversal itself is not tested; only that each order is one
  § 51.014(a)(8) reaches.
- Block gap: the block would call the denial of a mere motion to reconsider
  appealable under (a)(8) too; *City of Houston v. Jones* (2012), followed
  here, says it starts no new appeal.

Claims reported stale read GV 22.001 and 22.225 through dates carried in the
facts. Not legal advice.
