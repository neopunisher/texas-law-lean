# Davis v. State

- Court: Court of Criminal Appeals of Texas (Panel 3)
- Docket: 62628 (642 S.W.2d 510)
- Decided: 15 December 1982
- CourtListener cluster: 1798677
- Block: `TxLaw.Rules.CR.JuryChargeAndPunishment`

## Facts (from the opinion)

Aggravated rape committed on 9 January 1978. The jury assessed life. At
punishment the State introduced a judgment of conviction for unauthorized use of
a motor vehicle, a Class A misdemeanor, on a plea of guilty (60 days). The
judgment recited that the defendant had been indicted for felony theft of an
automobile and that the charge was reduced to the lesser offense.

## What the court decided

The conviction was proper evidence. The recital of the felony charge should have
been deleted under art. 37.07, but the error was harmless beyond a reasonable
doubt. Affirmed. Judge Dally disagreed that deletion was required.

> "the information on the judgment of conviction that refers to the fact that
> the appellant had been charged with committing a felony offense should have
> been deleted."

Results checked:

1. The misdemeanor conviction was admissible as prior criminal record.
2. The felony accusation that did not end in a conviction was not admissible.

## Formalization notes

- Governing date: the offense, 9 January 1978.
- The recital of the felony charge is treated as evidence of an act with no
  conviction, probation or suspended sentence (`convictedOrProbated := false`).
  `couldBeFoundBRD := true` is the assumption most favourable to admission; a
  1978 offense is before 1 September 1993, so it does not matter.
- Not modelled: the harmless-error ruling (constitutional standard, not
  art. 36.19, and not a charge error), the reputation witness, the extraneous
  offense remark at guilt, and the jury argument.
- Not legal advice.
