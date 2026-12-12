# Landrian v. State

- Court: Court of Criminal Appeals of Texas
- Docket: PD-1561-07
- Decided: 8 October 2008 (268 S.W.3d 532)
- CourtListener cluster: 1488121
- Block: `TxLaw.Rules.PE.AssaultGrading`

## Facts (from the opinion)

On 19 December 2003, at the end of a Christmas party, Landrian threw a beer
bottle that hit Luis Brizuela in the left eye; the eye was later removed. He
was charged with aggravated assault by either (1) intentionally or knowingly
causing bodily injury using a deadly weapon, the bottle, or (2) recklessly
causing serious bodily injury by throwing it. The verdict was general.

## What the court held

The court of appeals required unanimity between the two theories. The CCA
reversed: the gravamen is causing bodily injury; serious injury and a deadly
weapon are alternative aggravators of one second-degree felony.

> "Normally, the offense of aggravated assault, regardless of which aggravating factor is used, is a second-degree felony."

Results checked:

1. Theory (1) alone: aggravated assault, second degree.
2. Theory (2) alone: aggravated assault, second degree.
3. Either way the offense is one of causing bodily injury (simple assault under
   § 22.01(a)(1) is made out on both).

## Formalization notes

- Governing date: the offense, 19 December 2003.
- Theory (1) is entered without serious injury (pain and impairment only) and
  with the bottle deadly as used; theory (2) with the lost eye and reckless,
  and the bottle in hand but not shown deadly. The split is the indictment's,
  so that each aggravator is tested alone.
- Whether a jury must agree between the theories is not computed by the block,
  and is not claimed; nor whether the bottle was in fact a deadly weapon.
- The block's own worked example uses this case.
- The checker marks claim 3 (`s2201a1`) stale only because that helper takes no date; the
  block's dated functions use the same helper for every day.

Not legal advice.
