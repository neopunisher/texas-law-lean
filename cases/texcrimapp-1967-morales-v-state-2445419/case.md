# Morales v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 31 May 1967
- CourtListener cluster: 2445419
- Blocks: `TxLaw.Rules.CR.PleasAndWaivers`, `TxLaw.Rules.CR.JuryChargeAndPunishment`

## Facts (from the opinion)

Morales was indicted for robbery with firearms (capital; the State waived death)
and for burglary. On 13 September 1966 he pleaded not guilty to the robbery
before a jury, then changed to guilty and waived the jury. The same day he
pleaded guilty to the burglary before the court, waiving a jury and consenting
in writing to stipulated evidence. This appeal is from the burglary; he
complained that he had no separate punishment hearing under art. 37.07 § 2(b),
and of cumulation.

## What the court decided

Affirmed. Art. 37.07 § 2(b) has no application to a plea of guilty before the
court. The opinion also says, of the robbery, that changing the plea and waiving
the jury is allowed where the State has waived death.

> "permissible in an otherwise capital case where the State has waived the death penalty in accordance with Article 1.14"

## Formalization notes

- Governing date: 13 September 1966, the day of both pleas.
- The burglary claim is the holding of this appeal. The robbery claim is a
  statement of law in this opinion applied to the companion case (its own appeal,
  416 S.W.2d 436, decided the same day).
- Cumulation (art. 42.08, former Penal Code arts. 1399, 1400) is not modelled.
- `bifurcated` reads art. 37.07 § 2(a) as it reads today.

## Finding: the robbery claim fails — suspected block error

`validWaiver` for `.capitalDeathWaived` on 13 September 1966 is `false`
(`.notWaivable`), because `capitalWaivable` opens the window only on 28 August
1967. Art. 1.14 of the 1965 Code, effective 1 January 1966, already said, as
quoted in Clardy v. State (1968): "When the State makes known to the court in
writing in open court that it will not seek the death penalty in a capital case,
the defendant may enter a plea of guilty before the court and waive trial by
jury as provided in Article 1.13". 28 August 1967 is when art. 1.15 was amended
to reach such cases, not when the waiver began. The window should open on
1 January 1966.

## Block review (later)

The analysis above describes the block before this review. Fixed. The capital waiver window now opens on 1 January 1966 (art. 1.14 of the 1965 Code, as quoted in Clardy). The robbery claim holds.
