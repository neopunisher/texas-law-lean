# Batten v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 25 February 1976 (533 S.W.2d 788)
- CourtListener cluster: 2447195
- Block: `TxLaw.Rules.CR.JurySizeAndPeremptoryChallenges`

## Facts (from the opinion)

The appellant was charged with capital murder (Penal Code § 19.03(a)(3)):
hiring James Bates to murder her husband. The offense occurred on 29 June
1974, the indictment was presented on 17 July 1974 and the trial began on
16 September 1974. The State gave no written notice that it would seek the
death penalty; the trial court held the death penalty was no longer in the
case, told the panel the only penalty was life, and allowed the appellant ten
peremptory challenges instead of fifteen.

## What the court held

The 1973 amendments removed the State's notice and waiver of the death penalty,
so capital-case procedure, including art. 35.15(a), applied. Reversed and
remanded.

> "Being convinced that the court fell into error in refusing to allow the appellant fifteen peremptory challenges in the trial of this capital case, the judgment must be reversed and the cause remanded."

Results checked:

1. The appellant was entitled to fifteen peremptory challenges.
2. Rejected (trial court): ten.

## Formalization notes

- Governing date: the start of trial, 16 September 1974 (strikes are a rule of
  trial procedure).
- `deathSought := false`: as a matter of fact no death penalty was sought or
  submitted. The court's point is that in 1974 this did not matter.
- One defendant tried (Bates is not tried with her in this opinion); district
  court; grade capital. No alternates are mentioned.

## Analysis

Under the text the block reads, art. 35.15(b) gives ten in "capital cases in
which the State does not seek the death penalty", so claim 1 fails and the
rejected result is what the block gives. Both are stale: in 1974 art. 35.15(a)
read "In capital cases both the State and defendant shall be entitled to
fifteen peremptory challenges" (quoted in *Rousseau v. State*, footnote 16, and
described in this opinion). The words "in which the State seeks the death
penalty" were added by Acts 1991, 72nd Leg., ch. 652, § 5, effective
1 September 1991. The court was right for its date; the block has no dated
version of art. 35.15.

The report's amendment list names only the 1983 act for art. 35.15: the source
note's 1973 and 1991 acts are not picked up by `tools/case.py`.
