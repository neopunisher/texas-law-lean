# McCain v. State

- Court: Court of Criminal Appeals of Texas; opinion by Keller, J.
- Decided: 22 March 2000 (22 S.W.3d 497)
- CourtListener cluster: 1376987
- Block: `TxLaw.Rules.PE.RobberyAndBurglary` (§§ 29.02, 29.03(a)(2))

## Facts (from the opinion)

McCain kicked in the complainant's kitchen door and hit her repeatedly. She saw
a long dark object partly sticking out of his back pocket, took it for a knife
and feared he would cut her. He did not touch, brandish or mention it. She
escaped; her car and pager were then missing. A butcher knife with a nine-inch
blade was found on him. Offense committed in 1995.

## What the court held

The court of appeals reformed the conviction to robbery. Reversed: the evidence
allowed finding the knife a deadly weapon by intended use, and used or
exhibited, since it was partly exposed or at least used to instill apprehension.

> "But the knife was partially exposed, and from that exposure, the factfinder could rationally conclude that the knife was exhibited during the criminal transaction"

The court added that had the knife been completely concealed, more facts would
have been needed.

Results checked:

1. The partly exposed knife was used or exhibited.
2. Aggravated robbery, not merely robbery.
3. A wholly concealed knife, with nothing more, would not be.

## Formalization notes

- `shown := true` is the fact that the knife stuck out of the pocket and was
  seen. `possessionHelped` is not set: that would put the court's "facilitated"
  into the facts.
- `capableAsUsed := true` is the court's first holding (a butcher knife carried
  during a violent attack), which the block takes as a finding. So claim 2
  tests only the "uses or exhibits" step and the grade, not deadliness.
- The offense day is not given; 1 June 1995 stands in (any day after 1 September
  1989 gives the same result). The theft and intent are as the jury found; the
  court of appeals' reformation to robbery leaves them undisputed.
- The block's reading of "uses or exhibits" cites this case, so agreement here
  checks the encoding, not an independent reading.

## Stale marks

The two claims on `Weapon.usedOrExhibited` are marked stale: the rule takes no
date, and the block also reads § 30.02, amended after 1995. §§ 29.02 and 29.03
read the same as in 1995. This is not a finding.

Not legal advice.
