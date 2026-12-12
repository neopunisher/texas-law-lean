# Ex parte Santellana

- Court: Court of Criminal Appeals of Texas (en banc)
- Docket: No. 63512 (606 S.W.2d 331)
- Decided: 15 October 1980
- CourtListener cluster: 1732418
- Block: `TxLaw.Rules.PE.RobberyAndBurglary` (the case is in the sex-offense
  sample because it distinguishes *Clark v. State*, an indecency case)

## Facts (from the opinion)

The indictment alleged that on or about 9 January 1974 Santellana, while in the
course of committing theft of money owned by the complainant and with intent to
obtain and maintain control of it, did "threaten and place the complainant in
fear of imminent bodily injury and death, by using and exhibiting a deadly
weapon, namely, a pistol". It did not allege that he did so intentionally or
knowingly. He was convicted of aggravated robbery and sought habeas relief.

## What the court held

The mental state of the threat is an element of robbery under § 29.02(a)(2) that
the indictment had to allege; the intent to obtain or maintain control of the
property is a different one and does not supply it:

> "We hold that the indictment is fundamentally defective."

Relief was granted and the prosecution under the indictment ordered dismissed.

Results checked:

1. What the indictment alleged is not aggravated robbery (nor robbery).
2. With "intentionally or knowingly" it would be aggravated robbery, first
   degree.

## Formalization notes

- Governing date: the offense, 9 January 1974 (the Penal Code took effect on
  1 January 1974).
- The ruling is about pleading. The claims test the element behind it: the
  `RobberyFacts` are the indictment's allegations, with `threatMental := .none`
  because none was alleged. The pleading rule, and fundamental defect as a
  ground for habeas corpus, are not modelled.
- The dissent's view (that "threaten" already carries intent) is stated as a
  rejected result: the block asks for the mental state separately, as the
  majority does.
