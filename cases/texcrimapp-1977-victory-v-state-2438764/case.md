# Victory v. State

- Court: Court of Criminal Appeals of Texas
- Docket: No. 50764 (547 S.W.2d 1)
- Decided: original submission 21 January 1976; State's motion for rehearing
  denied 3 November 1976; second motion overruled 9 March 1977
- CourtListener cluster: 2438764
- Block: `TxLaw.Rules.PE.SexualOffenses`

## Facts (from the opinion)

The indictment alleged that Victory did "knowingly and intentionally engage in
sexual contact with J_____ V_____, a child younger than 17 years and not then
the spouse of the Defendant, by touching the genitals of the said J_____
V_____." It did not allege "intent to arouse or gratify the sexual desire of any
person". Victory moved to quash; the motion was overruled; the jury assessed two
years.

## What the court held

The intent in the definition of "sexual contact" (former § 21.01(2)) is part of
the description of the offense and had to be alleged. The judgment was reversed
and the cause dismissed. On rehearing:

> "The intent is, then, a material fact and, indeed an essential part of the description of the offense."

Results checked:

1. A knowing and intentional touching of the child's genitals without the intent
   to arouse or gratify is not indecency with a child.
2. With that intent, the same allegations are the offense.

## Formalization notes

- Governing date: the offense date is not in the opinion. The offense was under
  the 1974 Penal Code and was on appeal by January 1976, so 1 January 1975
  stands in. The wording of § 21.01(2) did not change until 27 August 1979.
- The ruling is about pleading. What a block computes is the element behind it:
  the facts here are the indictment's allegations, with `intentToArouse` false
  because the indictment did not allege it. The pleading rule itself (art.
  21.05 and the motion to quash) is not modelled.
- The child's age and sex are not stated beyond "younger than 17". The first
  claim is made for every age under 17.
- `monthsActorOlder := 240` stands for an adult actor; no age defense is
  mentioned. It matters only to the second claim.
