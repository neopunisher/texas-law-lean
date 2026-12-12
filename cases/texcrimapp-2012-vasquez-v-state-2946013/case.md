# Vasquez v. State

- Court: Court of Criminal Appeals of Texas
- Docket: PD-0321-11
- Decided: 3 October 2012
- CourtListener cluster: 2946013
- Block: `TxLaw.Rules.CR.JuryChargeAndPunishment`

## Facts (from the opinion)

Vasquez was tried for an aggravated robbery committed on or about 14 November
2008, as the getaway driver. The charge defined the law of parties in the
abstract, and the application paragraph said "acting alone or as a party (as
herein defined)". At the charge conference he objected and asked that the
parties language be applied more explicitly. The judge overruled the objection
and asked whether the change was in written form; it was not. The jury
convicted.

## What the court held

The court of appeals, following the plurality in *Johnson v. State* (1987),
found reversible error without the usual harm analysis. The Court of Criminal
Appeals reversed: objected-to error of this kind gets the ordinary *Almanza*
analysis, not a per se finding of harm, and any error here was harmless.

> "We conclude that the usual Almanza factors apply"

Results checked:

1. The objection preserved the complaint.
2. No automatic reversal: the record has to be weighed.
3. The court of appeals' reversal without weighing is rejected.

## Formalization notes

- `means := .dictated`: the objection was stated on the record at the charge
  conference and not put in writing. `specifiesGround := true`: counsel said
  what wording he wanted.
- The trial date is not given; 1 January 2009 stands in (any date after
  1 September 1975 gives the same result).
- `lawNeverApplied := false` and `abstractOnly := false`: the charge had an
  application paragraph, and the complaint is about that paragraph.
- Harm: the finding that the error was harmless is a weighing of the four
  *Almanza* factors, which the block does not do. It is not claimed.
- The concurrence (cluster 2946014) is not formalized separately.
- Governing date: the offense, 14 November 2008.

Not legal advice.
