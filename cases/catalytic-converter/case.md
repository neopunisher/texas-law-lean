# Catalytic converter theft (a made-up case)

An example, invented to exercise the checker. Not a real case.

## Facts as told

On 3 March 2024 the defendant sawed the catalytic converter off a parked car
belonging to a 71-year-old woman. A replacement costs $1,800; the part itself
would bring about $300 as scrap. When he was stopped a block away he had a
pistol in his waistband. He has one prior conviction for theft (Class B, 2019).
He was never out of Texas, and no earlier charge was filed.

## What was decided or claimed

1. The indictment, presented on 1 April 2027, charged theft as a felony of the third degree.
2. The defense moved to dismiss: the limitation period had run.
3. In a separate civil suit under the Texas Theft Liability Act the jury found
   $1,800 in actual damages and $2,500 in additional damages, and judgment was
   entered for $4,300.

## Formalization notes

- Blocks: `TxLaw.Rules.Theft` (grade), `CR.CriminalLimitations` (art. 12.01 period),
  `CP.TheftLiabilityAct` (recovery).
- `value` is the $300 scrap figure; (e)(4)(G) grades a catalytic converter by
  replacement cost, which is entered separately. Which figure is "value" under
  § 31.08 does not change the grade here: (e)(4)(G) applies either way.
- 71 years old is "elderly individual" (§ 22.04(c)(2): 65 or older) for (f)(3)(A).
- The pistol is (f-1)(2) "possessed a firearm during the commission of the offense".
- Not modelled: whether the taking was theft at all (§ 31.03(a)–(b)), and the
  prior conviction's effect beyond (e)(2)(B)/(e)(4)(D) (none here, value aside).
