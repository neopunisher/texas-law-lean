# Hart v. State

- Court: Court of Criminal Appeals of Texas (W. C. Davis, J.)
- Decided: 28 March 1979 (581 S.W.2d 675)
- CourtListener cluster: 2463323
- Block: `TxLaw.Rules.CR.JuryChargeAndPunishment` (art. 37.09)

## Facts (from the opinion)

Appellant attacked the complainant with a knife outside a Dallas tavern, chased
her, and stabbed her in the stomach and shoulder (twenty stitches). Indicted
for attempted murder: that he "knowingly and intentionally with intent to
commit the offense of murder, attempt[ed] to cause the death of (complainant)
by stabbing (complainant) with a knife." The jury convicted of aggravated
assault.

## What the court decided

Affirmed. The evidence supported aggravated assault on either serious bodily
injury or a deadly weapon, and the attempted murder indictment alleged both:

> "Such language included the lesser offense of aggravated assault."

Results checked:

1. The indictment includes aggravated assault by causing serious bodily injury.
2. It includes aggravated assault by using a deadly weapon.
3. Art. 37.09(1), on the words, is met for both.

## Formalization notes

- Governing date: the offense date is not stated; 1 June 1977 stands in (art.
  37.09 has not changed since 1 January 1974).
- Attempted murder is encoded as the block's `attempt` field says (the murder
  fields with `attempt := true`). Its elements are what the court reads the
  indictment to allege: a knife used as a deadly weapon.
- The sufficiency rulings are not checked: serious bodily injury and whether the
  knife was capable of causing death as used are inputs of
  `PE.AssaultGrading`, so a claim would only repeat the court's answer.

## Analysis (claims 1 and 2 fail: suspected block error)

`lesserIncluded` returns `false` whenever the offense charged is an attempt and
the lesser offense is not: it then runs only art. 37.09(4), which needs the
lesser offense to be an attempt. Clause (1), "it is established by proof of the
same or less than all the facts required to establish the commission of the
offense charged", has no such limit, and `s3709_1` is `true` on the same values.
See *Teal* (cluster 2430739). Art. 37.09 reads today as it did in 1974, so the
*stale* mark (from the block's other sections) does not explain the failure.

## Update: block revised

`lesserIncluded` now tries art. 37.09(1) for a completed offense under a charged attempt, against the facts and injury the attempt averments show were done (`averred`, `injuryAverred`). 'By stabbing' averred bodily injury, so the deadly-weapon claim holds. Claims 1 and 3 are now `#disputed`: an attempt 'tends but fails' (Penal Code § 15.01(a)) and proving it proves no serious injury, so assault by causing one is not proof of 'the same or less than all the facts' (art. 37.09(1)). The court read 'attempt to cause death' as alleging serious bodily injury. The analysis above, of a failing gate, no longer applies.
