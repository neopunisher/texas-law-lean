# State v. Webb

- Court: Court of Criminal Appeals of Texas (en banc)
- Docket: 1901-98
- Decided: 1 March 2000 (12 S.W.3d 808)
- CourtListener cluster: 1580811
- Block: `TxLaw.Rules.PE.RepeatFelonyOffenders`

## Facts (from the opinion)

Webb was convicted on two counts of possession of a controlled substance, each a
non-aggravated state jail felony (Health & Safety Code § 481.115(b), Penal Code
§ 12.35(a)). The indictment had two enhancement paragraphs, each alleging two
sequential prior felonies. The trial court found the priors true, enhanced the
punishment to the second degree range under § 12.42(a)(2), refused to enhance it
again under § 12.42(d), and assessed twenty years.

## What the court decided

Affirmed. A state jail felony whose punishment is enhanced under § 12.42(a)(2)
is still "a state jail felony punishable under Section 12.35(a)", so § 12.42(d)
does not apply.

> "Regardless of the enhancement, appellee was tried for a state jail felony
> punishable under § 12.35(a)"

Results checked:

1. The punishment is that of a second degree felony.
2. It is not the habitual range of 25 to 99 years or life (the State's position).

## Formalization notes

- Governing date: the opinion does not give the offense date. 1 January 1997 is
  used; § 12.42(a)(2) and (d) read the same from 1 January 1996 to 31 August
  2007, and the appeal was already pending in 1998.
- The four priors are `kind := .other`: the opinion calls them felonies, and the
  trial court applied (a)(2), not (a)(1). The second pair is placed after the
  first; the day numbers only fix the order.
- The two counts are alike, so one value stands for both.
- The weight of the substance is not stated, so § 481.115 is not run.
