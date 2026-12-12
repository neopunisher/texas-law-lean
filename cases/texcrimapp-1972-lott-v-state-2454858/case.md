# Lott v. State

- Court: Court of Criminal Appeals of Texas
- Docket: 44716
- Decided: 29 March 1972 (480 S.W.2d 743)
- CourtListener cluster: 2454858
- Block: `TxLaw.Rules.CR.JuryChargeAndPunishment`

## Facts (from the opinion)

Lott was convicted of attempted burglary (four years, assessed by the jury). At
the punishment stage the State introduced a 1946 conviction for felony theft
and a 1957 Oklahoma conviction for possession of narcotics. He argued that they
were too remote.

## What the court held

No error:

> "the law places no limitation by reason of remoteness of prior convictions"

offered to show prior criminal record under art. 37.07, § 2(b).

Results checked:

1. The old convictions were admissible at punishment, whatever their age.

## Formalization notes

- `convictedOrProbated := true`. The block's `extraneousAdmissible` has no age
  input for a conviction, which is the rule the court stated; the claim cannot
  vary with the 1946 date.
- The offense date is not given; the decision date stands in (any date before
  1 September 1993 gives the same result).
- Not tested: the record's silence about counsel, former jeopardy after a
  mistrial the defendant consented to, the instruction to disregard.
- Governing date: before 29 March 1972.

## Stale claims

The claims use the dated rule `extraneousAdmissible`, and are still marked
*stale* only because art. 37.09 (amended effective 1 January 1974) is not in
the block's `versioned` list. These claims do not use art. 37.09.

Not legal advice.
