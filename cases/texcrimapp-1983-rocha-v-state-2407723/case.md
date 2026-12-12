# Rocha v. State

- Court: Court of Criminal Appeals of Texas (en banc on rehearing)
- Docket: 62893
- Decided: 16 June 1982; on the State's motion for rehearing 13 April 1983 (648 S.W.2d 298)
- CourtListener cluster: 2407723
- Blocks: `TxLaw.Rules.CR.JuryChargeAndPunishment` (art. 37.09), `TxLaw.Rules.PE.AssaultGrading`

## Facts (from the opinion)

The indictment alleged that Rocha knowingly and intentionally attempted to
cause the death of Victor Velasquez by shooting him with a handgun (attempted
murder). At his request the court charged aggravated assault: intentionally,
knowingly or recklessly causing bodily injury by use of a firearm, or serious
bodily injury. He was convicted of aggravated assault, 10 years probated, and
did not object to "recklessly" at trial.

## What the court held

On original submission a panel reversed: "recklessly" was not alleged. On
rehearing the court affirmed: aggravated assault is a lesser included offense
of attempted murder under art. 37.09(1) and (3), and reckless is included in
the intentional and knowing states alleged.

> "aggravated assault may be a lesser included offense of attempted murder under Article 37.09(1) and (3)"

Results checked:

1. Reckless aggravated assault by shooting is a lesser included offense of the
   attempted murder alleged.
2. Recklessly shooting and injuring him is aggravated assault (third degree
   under the text before 1 September 1979).

## Formalization notes

- The offense charged is entered as the block's `Offense` docstring says: the
  fields describe murder (intentional, death), `attempt := true`, with the one
  fact averred, shooting him with a handgun.
- The lesser offense: reckless, bodily injury (the court's application
  paragraph), the same victim, the same shooting. "By the use of a firearm" and
  "by shooting with a handgun" are entered as one fact.
- Offense date: not stated. The rehearing opinion quotes § 22.02(a)(1) and (3),
  the numbering before 1 September 1979; 1 January 1978 stands in.
- The checker marks claim 1 *stale* because art. 37.07, another section this
  block reads, has been amended since 1983. Art. 37.09 is what the claim turns
  on, and the report lists no amendment to it: this is a real failure.
- The panel's original view (recklessness not alleged) is not entered as a
  `#rejected` claim: the block answers "not included" for a different reason,
  so it would only repeat claim 1.

## Analysis

Claim 1 fails, and it is the block that is off. `lesserIncluded` compares under
art. 37.09(1)–(3) only when both offenses have the same `attempt` flag;
otherwise it asks only (4), which requires the *lesser* offense to be the
attempt. So a completed offense is never included in a charged attempt, whatever
is pleaded. The statute has no such limit: an offense is included if "(1) it is
established by proof of the same or less than all the facts required to
establish the commission of the offense charged". Here the facts pleaded
(shooting the man with a handgun, intending to kill) take in injuring him with
a firearm, and the court has so held repeatedly (*Teal* 1976, *Williams* 1981,
this case, *Ethridge*). The report shows `s3709_1 = true` beside
`lesserIncluded = false`: paragraph (1) is met and the flag alone defeats it.
Suggested fix, for the block's author: try (1)–(3) against a charged attempt,
using the facts the indictment avers.

Not legal advice.

## Update: block revised

`lesserIncluded` now tries art. 37.09(1) for a completed offense under a charged attempt, against the facts and injury the attempt averments show were done (`averred`, `injuryAverred`). 'By shooting him' averred bodily injury. The analysis above of a failing claim no longer applies.
