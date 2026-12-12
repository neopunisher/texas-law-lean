# Harris v. State

- Court: Court of Criminal Appeals of Texas
- Docket: PD-1298-03
- Decided: 12 January 2005 (153 S.W.3d 394)
- CourtListener cluster: 1401328
- Same case: cluster 2937078 is a second copy of this opinion.
- Blocks: `TxLaw.Rules.HS.MarihuanaGrading`,
  `TxLaw.Rules.PE.RepeatFelonyOffenders`

## Facts (from the opinion)

Harris was convicted of possessing more than five but less than fifty pounds of
marihuana. The State offered evidence of prior felonies. On 28 October 2002 the
trial court, which did not specifically find the enhancements true on the
record, sentenced him to ten years. The next day it said it had found them true,
that the minimum was therefore twenty-five years, and resentenced him to
twenty-five.

## What the court decided

Reversed. The ten-year sentence was authorized, so raising it the next day
violated the Double Jeopardy Clause.

> "Because the ten-year sentence was a valid and authorized sentence under the
> Texas Penal Code, the trial court's second pronouncement of a 25-year sentence
> the following day was an unconstitutional 15-year increase."

Results checked:

1. The offense is a third degree felony.
2. With no enhancement found true, the punishment is that of a third degree
   felony, and ten years is within its range.
3. Ten years was not below a required minimum (the court of appeals upheld the
   resentencing).

## Formalization notes

- Governing date: the offense date is not given; 1 January 2002 is used.
- "More than five but less than fifty pounds" is entered as 20 pounds.
- `asSentenced` has no priors because the majority read the first sentencing
  record as containing no finding of true. That reading of the record is the
  disputed point (Price, J., dissented) and is an input here, not something a
  block computes. What the claims test is what follows: the grade from the
  weight, and whether ten years is inside the range for that grade.
- With the priors found true and in sequence the block gives 25 years to life
  (`ifFound`, shown by `#rules` only; the majority did not decide it).
- Double jeopardy itself is not modelled.
