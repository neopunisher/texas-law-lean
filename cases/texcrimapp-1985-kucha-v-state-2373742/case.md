# Kucha v. State

- Court: Court of Criminal Appeals of Texas (en banc)
- Decided: 6 March 1985
- CourtListener cluster: 2373742
- Blocks: `TxLaw.Rules.CR.JuryChargeAndPunishment`, `TxLaw.Rules.PE.RepeatFelonyOffenders`

## Facts (from the opinion)

Indicted for aggravated robbery with two prior robbery convictions (15 June
1972) alleged under § 12.42(b); convicted of the lesser offense of robbery;
27 years. Appellant pled "not true" to the priors, which the State proved with a
pen packet and a fingerprint expert. The charge gave the range if either prior
was found true (5 to 99 years or life) but not the range if found untrue (2 to
20 years). The only objection was to the pen packet's certification, and
counsel argued to the jury that appellant was a second offender.

## What the court held

The charge was erroneous, but the error was not fundamental: the prior was not
really contested and was proven. Affirmed.

> "we hold that the failure of the court to charge on the range of punishment if the enhancements were found to be untrue, was not so harmful that it deprived appellant of a fair and impartial trial."

Results checked:

1. With one prior found true, robbery is punished as a first degree felony.
2. With none, it is a second degree felony, 2 to 20 years.
3. The unobjected error does not reverse.

## Formalization notes

- Offense and trial dates not stated; offense entered as 1 January 1979 and
  trial as 1 January 1980 (the court of appeals decided in 1981). The priors are
  of 1972. `RepeatFelonyOffenders` dates its text only from 1 September 1994, so
  claims 1 and 2 are read against today's § 12.42(b) and are reported as stale.
- `contested := false` is the court's description of the record ("The fact of
  the prior convictions was not a contested issue at all"). With
  `contested := true` the block leaves the result to the weighing of harm
  (`none`), which matches the court's remark that the issue would then "not be
  so clearcut".
