# Castillo v. State

- Court: Court of Criminal Appeals of Texas (per curiam)
- Decided: 15 January 2003
- CourtListener cluster: 5275616
- Block: `TxLaw.Rules.PE.DwiGrading`

## Facts (from the opinion)

Castillo was convicted of felony DWI committed in 1999. The prior convictions
alleged to make it a felony were for offenses committed more than ten years
before. Outside the jury's presence the State showed that he had committed an
intervening intoxication offense in 1996 and been convicted (former
§ 49.09(e)). The jury assessed 45 years on two prior aggravated assault
convictions.

## What the court decided

The Third Court of Appeals held the intervening conviction had to be proved to
the jury and reformed the judgment to Class B DWI. The Court of Criminal Appeals
reversed, following Weaver v. State, and affirmed the trial court's judgment:

> "§ 49.09(e) is more akin to a rule of admissibility."

Results checked:

1. Third degree felony DWI: the intervening conviction lets the remote priors be
   used.
2. Rejected: Class B.

## Formalization notes

- The remote priors' number and dates are not given. Two are used, committed
  and adjudged in 1987 and 1988 (any dates before 1989 serve). The 1996
  offense's days are not given; 1 June (offense) and 1 December (judgment) stand
  in. It is `alleged := false`: it counts only as the intervening conviction.
- The offense day in 1999 is not given; 1 June 1999 stands in.
- `gradeOn` has no version before 2000, so `gradeIn .v2000` (the H.B. 1059
  text) stands in. Former (e) as quoted in the opinion's footnote is that text
  without § 49.065.
- Without the 1996 conviction the same dated rule gives Class B, so the result
  turns on former (e).
- The § 12.42(d) sentence is not at issue and is not modelled here.
