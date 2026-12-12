# Evans v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 17 September 1980
- CourtListener cluster: 1732175
- Block: `TxLaw.Rules.CR.JuryChargeAndPunishment`

## Facts (from the opinion)

Aggravated robbery on 14 December 1976. The charge defined "theft" and "in the
course of committing theft", but the paragraph applying the law to the facts set
out the elements of theft instead and left out "without the owner's effective
consent". The appellant first complained on appeal.

## What the court held

Reversed and remanded:

> "A jury charge which authorizes a conviction without requiring the jury to
> find all of the elements of the offense charged is fundamentally defective."

## Formalization notes

- Trial date: not stated; 1977 assumed. It matters only to how an objection
  could have been made, and there was none.
- `convictsOnUnallegedTheory` and `lawNeverApplied` are both false. The paragraph
  applied the law to the facts and followed the theory indicted; its fault was a
  missing element. `Review` has no field for that.
- The robbery elements themselves are not in dispute and were not formalized.
- Not legal advice.

## Analysis

The error and preservation claims hold. The result fails: the block gives
`some false` (affirmed), because before *Almanza* its `fundamental` covers only a
conviction on an unalleged theory and a charge that never applies the law. The
court applied a third situation, an application paragraph that authorizes
conviction without finding every element (citing *Thompson v. State*, 574 S.W.2d
103, and *West v. State*, 572 S.W.2d 712). This is a gap in the block, not in the
court or the formalization. *Williams v. State* (cluster 1796934) is the same.

## Update: block revised

`Review` now has `elementOmitted`, and pre-*Almanza* `fundamental` includes it (*Evans*). The formalization sets it, so the analysis above of a failing claim no longer applies.
