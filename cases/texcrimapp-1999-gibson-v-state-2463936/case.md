# Gibson v. State

- Court: Court of Criminal Appeals of Texas
- Docket: 1267-98
- Decided: 30 June 1999 (995 S.W.2d 693)
- CourtListener cluster: 2463936
- Block: `TxLaw.Rules.PE.DwiGrading`

## Facts (from the opinion)

Gibson was indicted on 23 January 1996 for DWI, alleging two prior convictions
of offenses relating to operating a motor vehicle while intoxicated: two
convictions for involuntary manslaughter, both entered 4 December 1989, for
killing two persons in one act of driving. He pleaded guilty and got ten years
and a $1,000 fine.

## What the court decided

Gibson argued that two convictions from a single act could count only once. The
Court of Criminal Appeals affirmed:

> "We hold the Fifth Court of Appeals correctly determined the State did not err in relying on appellant’s two previous convictions for involuntary manslaughter based on two deaths arising out of a single illegal act in order to prove the instant offense was a third degree felony."

Results checked:

1. Third degree felony under § 49.09(b).
2. The ten-year sentence is the maximum for that grade.

## Formalization notes

- `priorOther := 2`: two convictions. Former involuntary manslaughter is not a
  § 49.08 offense, so it is not counted in `priorManslaughter`. That the two
  arose from one act is not a field: § 49.09(b) counts convictions ("two
  times"), and the block reads it so, which is the point the court decided.
- The offense date is not given; 1 December 1995 stands in. `gradeOn` has no
  version before 2000, so `gradeIn .v2000` (the H.B. 1059 text) stands in for the
  1995 text of § 49.09(b), which the block's notes say differs only in lacking
  amusement rides.
