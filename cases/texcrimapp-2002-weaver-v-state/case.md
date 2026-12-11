# Weaver v. State

- Court: Court of Criminal Appeals of Texas (en banc)
- Docket: 2151-01 (listed as 215101)
- Decided: 11 September 2002 (87 S.W.3d 557)
- CourtListener cluster: 2005028
- Block: `TxLaw.Rules.PE.DwiGrading`

## Facts (from the opinion)

Weaver was indicted for felony DWI committed 24 June 2000, alleging prior DWI
convictions entered 10 August 1990 and 17 January 1984. Both were more than
ten years old, so under former § 49.09(e) (as in force in 2000) they could be
used only if there was an intervening intoxication conviction within ten
years. The State proved to the judge, outside the jury's presence, a DWI
conviction of 17 February 1997. The jury convicted of felony DWI and assessed
39 years (habitual enhancement).

## What the court decided

The Sixth Court of Appeals held the § 49.09(e) intervening conviction was an
element that had to go to the jury and reformed the judgment. The CCA
reversed: § 49.09(e) is not an element, it is a rule of admissibility for the
judge, and the felony DWI conviction stands.

> "Texas Penal Code §§ 49.04 and 49.09(b) define felony driving while
> intoxicated (DWI) as DWI plus two prior intoxication-related convictions."

Results checked:

1. Felony DWI (third degree) under § 49.09(b), with all three priors.
2. The same on the two priors alleged.

## Formalization notes

- Governing date: the offense, 24 June 2000.
- The block has no counterpart of former § 49.09(e) (the ten-year remoteness
  rule, repealed effective 1 September 2005, Acts 2005, 79th Leg., ch. 996):
  every prior counts. Here (e) was satisfied by the 1997 conviction, so the
  missing rule does not change the result.
- `priorOther := 3` (the 1984, 1990 and 1997 convictions). The block reads
  "two times" in (b)(2) as "two or more" (docstring of `s4909b2`); with three
  priors the exact reading would give no felony under (b)(2). The second claim
  uses only the two alleged priors, for which both readings agree.
- The 39-year sentence rests on habitual-offender enhancement (§ 12.42), not
  modelled.

## Analysis

Both claims hold but are stale: the block reads today's § 49.09, which has
been amended many times since 2000, notably the 2005 repeal of subsection (e)
(Acts 2005, 79th Leg., ch. 996), the remoteness rule this case is about. The
result is the same because the 1997 intervening conviction satisfied former
(e). A dated rule for § 49.09 with a pre-2005 version applying (e) is needed to
check cases like this and *Ex parte Sparks* on the raw facts.

## Dated rules (2026-12-11)

The claims now use `PE.DwiGrading.gradeOn` with the offense date, 24 June 2000,
which picks the text of § 49.09 as H.B. 1059 (1999) left it (`v2000`), with
former (e). The facts gained the three priors' dates (`record`): 1984
(offense 23 November 1983), 1990 (offense 2 May 1990) and 1997. The 1997 offense
date is not in the opinion; its judgment date, 17 February 1997, stands in
(any date after 24 June 1990 gives the same result). Both claims hold: the 1984
and 1990 offenses were committed more than ten years before, but the 1997
conviction is for an offense committed within the ten years, so former (e)
bars neither, and two (or three) priors make the offense third degree. In the
second claim the 1997 conviction is in the record but not alleged
(`alleged := false`): it counts only as the intervening conviction, as in the
opinion. Without it (`record := [p1984, p1990]`) the dated rule gives Class B.
