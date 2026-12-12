# Tapps v. State

- Court: Court of Criminal Appeals of Texas
- Docket: PD-0946-08
- Decided: 30 September 2009
- CourtListener cluster: 2941509
- Also CourtListener cluster 2941508 (the same opinion entered twice)
- Block: `TxLaw.Rules.PE.UnlawfulCarryingWeapons`

## Facts (from the opinion)

Tapps was indicted under § 46.04(a)(1). The felony alleged was his conviction of
14 December 2004 for failure to comply with sex-offender registration, a state
jail felony, for which he got seven months in a state jail. A jury convicted
him. The opinion says the facts of the possession do not matter and does not
state them.

## What the court decided

Affirmed. A state jail felony is a "felony" for § 46.04(a). The court rejected
the argument that a felony needs a year or more in a penitentiary.

> "we are compelled to conclude that persons convicted of state-jail felonies
> may be prosecuted under Section 46.04."

Results checked:

1. The state jail conviction makes him a felon.
2. The possession falls under (a)(1).
3. Third degree felony.
4. Rejected: no offense because the prior was only a state jail felony.

## Formalization notes

- Governing date: the possession, which the opinion does not date. 1 January
  2006 stands in.
- Release date: not stated. The conviction date is used, the earliest possible.
- The weapon's kind is not stated (`otherFirearm := true`).
- This is a thin test. The block has no notion of a prior's grade: whether an
  offense is "designated as a felony" is an input. It is derived here from
  `Grade.isFelony`, so what is tested is that the grade order in `Core` counts
  state jail as a felony, and that (f)-(g) do not then require a penitentiary
  year ((f) lists three alternatives).
- The 32-year habitual sentence (§ 12.42) was not at issue and is not checked:
  the opinion does not say which two enhancements were found or their dates.

## Analysis

The court's reasoning (§ 1.07(a)(23) with § 12.04) matches the alternative in
(f)(1). Subsections (f) and (g) took effect on 1 September 2009 (H.B. 2730),
after the offense, and the opinion does not apply them. The claims read today's
text and are marked stale (the checker names H.B. 1927 (2021) on § 46.02).
