# Allen v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 3 March 1976
- CourtListener cluster: 2447124
- Block: `TxLaw.Rules.PE.AssaultGrading`

## Facts (from the opinion)

On the night of 7 February 1975 in Abilene, officers Cox and Valdez, in police
uniforms with badges, told Allen he was under arrest. He resisted being
handcuffed and, while Valdez tried to cuff his ankles, kicked him with heavy
boots; one kick struck Valdez on the nose. The nose did not bleed and Valdez did
not seek treatment, but it hurt, swelled and was sore for three or four days.
Allen testified that he only pulled away. The jury, instructed on resisting
arrest, convicted of aggravated assault; punishment was five years.

## What the court decided

Affirmed. The testimony shows physical pain, so bodily injury to a peace officer
under the 1974 § 22.02(a)(2); resisting arrest was for the jury and it rejected
it.

> "this testimony shows he suffered physical pain, and it is sufficient to support the jury verdict."

Results checked:

1. Pain, swelling and soreness without bleeding or treatment is bodily injury.
2. Aggravated assault on a peace officer, third degree (five years).

## Formalization notes

- Governing date: the offense, 7 February 1975, under the 1974 § 22.02. Today
  the same facts would not be aggravated assault (no serious injury or weapon);
  the dated rule is what gives the court's result.
- `pain := true` only, the basis the court gave. Swelling and two small cuts on
  the hand would add `impairment` and not change the result.
- `injuryMens := intentional`: intent was controverted; the jury found it, and
  the court noted the extraneous assault was admissible on it.
- `actorKnewRole`, `uniformOrBadge`, `performingDuty`, `dutyLawful`: uniformed
  officers making an arrest the officer announced.
- Not modelled or not tested: resisting arrest (§ 38.03); the extraneous
  offense, impeachment and reputation evidence points.

Not legal advice.
