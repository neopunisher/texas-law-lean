# Ochoa v. State

- Court: Court of Criminal Appeals of Texas (en banc)
- Docket: No. 1571-97 (982 S.W.2d 904)
- Decided: 16 December 1998
- CourtListener cluster: 2452763
- Block: `TxLaw.Rules.PE.SexualOffenses`

## Facts (from the opinion)

Ochoa was convicted both of aggravated sexual assault of a child
(§ 22.021(a)(1)(B)(i)) and of indecency with a child by contact
(§ 21.11(a)(1)) on 16 June 1994. The child was his six-year-old niece. The
evidence for that day was her report to an aunt that he "put his thing in my
butt". No evidence showed a second act that day.

## What the court held

One act was shown, which the jury could read either as penetration (aggravated
sexual assault) or as contact with intent to arouse or gratify (indecency). The
State should have elected, or had indecency submitted only as a lesser included
alternative. The court of appeals' vacating of the indecency conviction was
affirmed.

> "The State was not entitled to seek convictions for two offenses because the evidence at trial shows that only one offense was committed."

Results checked:

1. Penetration of the child's anus is aggravated sexual assault.
2. Contact alone, with that intent, is indecency and not aggravated sexual assault.
3. The one act is not two offenses (the State's two convictions rejected).

## Formalization notes

- Governing date: the offense, 16 June 1994 (dated rules).
- `monthsActorOlder := 144`: the opinion gives no age for Ochoa. He is the
  child's uncle and an adult, so at least twelve years older. Left at the
  default `0` the age defense of § 21.11(b) would apply wrongly.
- "In my butt": penetration of the anus. The contact count alleged touching the
  female sexual organ; for the contact-only reading it is entered as a touching
  of the anus or genitals, which covers either.
- Intent to arouse or gratify: the court held the evidence raised it.
- The one-offense claim enters the contact as part of the penetration
  (`onWayToPenetration := true`), because the court found a single act on the
  16th. That is the court's reading of the evidence, taken as a fact. If the two
  counts were read as two acts (penetration of the anus and a separate touching
  of the genitals) `separateOffenses` would give two offenses. So claim 3 tests
  the merger rule only on the premise of one act.
- The lesser-included holding rests on *Cunningham*'s proof-at-trial approach,
  which the art. 37.09 block (following *Hall v. State*, 2007) does not use; it
  is not claimed here.
