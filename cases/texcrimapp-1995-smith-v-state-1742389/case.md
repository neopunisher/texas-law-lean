# Smith v. State

- Court: Court of Criminal Appeals of Texas (en banc)
- Docket: 71496
- Decided: 20 September 1995 (907 S.W.2d 522)
- CourtListener cluster: 1742389
- Block: `TxLaw.Rules.CR.JurySizeAndPeremptoryChallenges`

## Facts (from the opinion)

On retrial, capital murder of a peace officer committed in August 1988; one
defendant, sentenced to death. During selection the court, on its own, gave the
defendant one extra peremptory challenge. He used fifteen challenges on the
main panel, objected to the twelfth juror saying he had none left, and was
refused more. The venireman he also complains of (Gomez) was seated as an
alternate.

## What the court held

Challenges for alternates and for the main jury are separate, so the complaint
about Gomez went only to the alternate; and the defendant still held the extra
challenge, so the point was not preserved (the court reached the merits anyway,
as the State did not argue preservation).

> "Under Article 35.15(d), V.A.C.C.P., strikes for alternates and strikes for the main jury are totally separate and may not be used in lieu of each other."

Results checked:

1. An alternate challenge cannot be used on the main jury, nor an ordinary one
   on an alternate.
2. The defendant was not out of challenges when the twelfth juror was seated.

## Formalization notes

- Governing date: the offense, August 1988 (day not given; the 1st stands in).
  The retrial date is not given.
- `alternates := 1`: the opinion shows at least one alternate and gives no
  number. With three or four the separation claims hold the same way.
- The extra challenge the court granted on its own is not statutory, so the
  block does not supply it; claim 2 adds it (`+ 1`) to the block's count.

## Analysis

The block agrees: `d_usable` keeps the two kinds apart, and fifteen statutory
challenges plus the granted one exceed the fifteen used. The claims are marked
stale only for the 2007 amendment of art. 33.011, which they do not use.
