# Rodriguez v. State

- Court: Court of Criminal Appeals of Texas (en banc)
- Docket: 67744, 67745
- Decided: April 17, 1985 (689 S.W.2d 227)
- CourtListener cluster: 1625272
- Block: `TxLaw.Rules.CR.PleasAndWaivers`

## Facts (from the opinion)

Offenses of 1979; indictments of August 1979. After written motions to
suppress and to dismiss (speedy trial) were lost, Rodriguez pleaded guilty
before the court to possession of heroin and to burglary of a habitation on an
agreed recommendation of 30 years, which was followed. In the heroin case the
State offered his written judicial confession that he "did then and there
knowingly and intentionally possess a controlled substance, namely: heroin",
and an exhibit of laboratory and offense reports to which he stipulated,
waiving confrontation.

## What the court held

The pretrial matters could be appealed. The suppression motion was rightly
denied. The evidence supported the heroin plea. In the burglary case the range
of punishment had been stated understandably. Affirmed.

> "Not only is the stipulated evidence sufficient but also appellant judicially
> confessed in writing"

## Formalization notes

- Governing date: the plea; its day is not stated. It followed the September
  1979 trial setting; October 1, 1979 stands in. Art. 1.15's rule used here
  did not change between 1971 and 1991.
- The elements are taken from the confession's words: knowingly and
  intentionally, possess, heroin.
- The "judicial confession" is coded as `swornConfession`. The opinion says
  "written", not "sworn"; a judicial confession is made in the plea proceeding
  and ordinarily sworn. This is an assumption to verify.
- The stipulated reports are coded as documents under the consent formalities.
  The court's written approval and filing are not recited (default true); the
  first evidence claim does not depend on them.
- The burglary admonishment is not claimed: the court found the range was
  correctly stated, and coding that would put the conclusion into the facts.
- Speedy trial and suppression are not modelled.
- Not legal advice.

## Analysis

The claims agree with the block. The appeal-permission claim is reported
*stale* because `needsPermission` takes no `Day` (the block models art. 44.02
with art. 26.13(a)(3), added from 1977 and 1979, and has no dated version of
it). This is a limit of the block, not a disagreement.
