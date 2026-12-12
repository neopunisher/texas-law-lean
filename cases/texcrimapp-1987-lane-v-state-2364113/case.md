# Lane v. State

- Court: Court of Criminal Appeals of Texas (en banc)
- Docket: 69254
- Decided: 9 December 1987 (743 S.W.2d 617)
- CourtListener cluster: 2364113
- Blocks: `TxLaw.Rules.PE.CapitalMurder`, `TxLaw.Rules.PE.CulpabilityAndParties`

## Facts

Lane robbed a Winn-Dixie cashier on 20 November 1982 and shot an employee,
Tammy Davis, dead on the way out. He was convicted of capital murder under
§ 19.03(a)(2).

The point tested here is not Lane's own shooting but the State's voir dire
hypothetical, put to jurors including the one who became the twelfth member of
the jury: a robber fires a shot into the ceiling to hurry the victim, meaning to
pull the trigger but not to kill; the bullet ricochets and kills him. The
prosecutor said this may be capital murder, because the intentional act of
firing caused a death during a robbery. The defense objected and was overruled.

## What the court decided

Reversed for error in jury selection. The hypothetical misstated the law of
capital murder: intent to engage in the act is not intent to cause the death. At
most the hypothetical was murder under § 19.02(a)(3) (felony murder).

> "The "shooting in the ceiling" hypothetical presented facts which do not
> constitute the offense of capital murder."

Results checked:

1. The intent to pull the trigger is intentional conduct as to its nature, not
   as to the result.
2. The hypothetical is not capital murder (the prosecutor's reading rejected).
3. At most it is murder.

## Formalization notes

- Governing date: the offense, 20 November 1982, although the facts tested are
  hypothetical; the law the court applied is the law of that offense.
- `intentionally` and `knowingly` of the death are computed with `s6_03a` and
  `s6_03b` from a `Mind` with no desire to kill and no awareness that death was
  reasonably certain. Those two facts are what a warning shot that ricochets
  supposes; the hypothetical states the desire only to fire.
- `dangerousActInFelony := true` takes the most the hypothetical could be, as
  the opinion does ("at the most"). Whether firing into a ceiling is "clearly
  dangerous to human life" is not decided.
- `age` and `actorAge` are not given; 30 stands for an adult. It affects no
  ground here.
- `PE.CapitalMurder` models § 19.03 only from 1 September 1994, so `gradeOn` on
  the 1982 date is `none`. The claims read § 19.03 as version `v1994`; (a)(2) as
  the opinion quotes it lists the same felonies for this case (robbery).
- Not modelled: the voir dire ruling itself, the harm from losing a peremptory
  strike, "deliberately" in art. 37.071, and the sufficiency of the evidence.

## Analysis

The rules agree with the court on all three points. The report marks the claims
stale: § 19.03 has been amended many times since 1982 (the block has no version
before 1994), and the culpability block's heading includes § 15.01, which these
claims do not use; §§ 6.03 and 19.02(a) (now (b)) read the same on this point.

Not legal advice.
