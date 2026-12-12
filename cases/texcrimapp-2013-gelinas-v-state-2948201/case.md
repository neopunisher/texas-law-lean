# Gelinas v. State

- Court: Court of Criminal Appeals of Texas
- Docket: PD-1522-11
- Decided: 15 May 2013
- CourtListener cluster: 2948201
- Blocks: `TxLaw.Rules.CR.StatementsAndSuppression`

## Facts (from the opinion)

A DPS trooper stopped Gelinas and he was charged with DWI. The one remaining
ground for the stop was that the light on his rear license plate was not white,
as Transportation Code § 547.322(f) requires. The trooper testified it was not
white; Gelinas, his wife, the in-car video and a photograph put that in issue.
The art. 38.23 instruction told the jury that if it found the light did not
comply, the stop was illegal and it must disregard the trooper's evidence.
Gelinas did not object.

## What the court decided

The instruction was error: it said the opposite of the law. The error did not
egregiously harm Gelinas, *Hutch v. State* was disavowed, and the judgment of
the court of appeals was reversed (lead opinion by Keasler, J., with
concurrences).

> "In truth, if the jury found that Gelinas was driving on a public road and
> failed to comply with the law requiring a white light, the stop would have
> been legal, not illegal, and thus the jury could have properly considered the
> testimony and conclusions of Trooper Marquez."

Results checked:

1. If the light did not comply, the stop was legal and its evidence admissible.
2. Rejected (the trial court's instruction): if the light did not comply, the
   evidence must be disregarded.

## Formalization notes

- Governing date: the opinion does not give the day of the stop; 1 January 2009
  is assumed. Art. 38.23 did not change in the period.
- `sawTrafficViolation := true` is the version the instruction itself supposes
  (the trooper saw a light that was not white), not a finding.
- **Limit of this test.** For a stop, the block's answer follows directly from
  that field. The test is only that the block puts the effect of a seen traffic
  violation the right way round.
- Egregious harm under *Almanza* and the disavowal of *Hutch* are not modelled.
