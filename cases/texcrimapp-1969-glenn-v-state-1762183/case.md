# Glenn v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 2 April 1969
- CourtListener cluster: 1762183
- Block: `TxLaw.Rules.CR.JuryChargeAndPunishment`

## Facts (from the opinion)

Glenn pleaded guilty before a jury to indecent exposure to a child under 16
(trial of 7 November 1967; seven years). Over objection the State put in, as
part of his prior criminal record, a judgment of 28 October 1964 placing him on
a two-year suspended sentence for indecent exposure. He argued that the repeal
of the suspended sentence law had left him no way to have it set aside.

## What the court held

The judgment was admissible under art. 37.07, § 3(a), as amended in 1967:

> "any probated or suspended sentence which has occurred prior to trial"

whether or not completed, may be made known at punishment.

Results checked:

1. The 1964 suspended sentence was admissible at punishment.

## Formalization notes

- `convictedOrProbated := true`: a judgment placing him on a suspended
  sentence, entered before trial.
- `couldBeFoundBRD := false`: not contended; it does not matter here.
- The offense date is not given; the trial date stands in (any date before
  1 September 1993 gives the same result).
- Not tested: the in-court identification, the guilty plea's effect, and the
  reputation witness who learned the reputation after the offense.
- Governing date: the trial, 7 November 1967.

## Stale claims

The claims use the dated rule `extraneousAdmissible`, and are still marked
*stale* only because art. 37.09 (amended effective 1 January 1974) is not in
the block's `versioned` list. These claims do not use art. 37.09.

Not legal advice.
