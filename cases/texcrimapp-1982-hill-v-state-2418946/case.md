# Hill v. State

- Court: Court of Criminal Appeals of Texas (en banc), on the State's petition for discretionary review
- Docket: 017-82 · Decided: 22 September 1982 (640 S.W.2d 879)
- CourtListener cluster: 2418946
- Block: `TxLaw.Rules.CR.JuryChargeAndPunishment`

## Facts (from the opinion)

Conviction for aggravated robbery committed 25 February 1979 (a knife, against
Paula Cagle). The indictment alleged "while in the course of committing theft".
The paragraph of the charge applying the law to the facts left that phrase out
and, spelling theft out in its place, did not require a finding that the
appropriation was without the owner's effective consent. The abstract part of
the charge did say that appropriation without consent is unlawful. The Court of
Appeals reversed for fundamental error.

## What the court held

Affirmed (the reversal stands). *Evans v. State* was not overruled.

> "The Court of Appeals correctly found fundamental error in the jury charge
> under Evans, supra. Accordingly, the judgment is affirmed."

Result checked: reversal without objection.

## Formalization notes

- No objection is treated as shown (`complaint := none`): the court decides the
  point as fundamental error. The trial day is not stated; 1 January 1980 is
  assumed and does not change the result.
- `convictsOnUnallegedTheory := false` and `lawNeverApplied := false`: the
  charge applied the law, on the indicted theory, but left out an element.
  Setting either flag to fit the result would put the holding into the facts.
- The block has no input for the abstract part supplying the missing element,
  which is what the dissents rely on.

## Analysis

The claim fails: `reversal` gives `some false` (affirmed). `fundamental` knows a
charge that convicts on an unalleged theory and a charge that never applies the
law to the facts, and nothing for an application paragraph that omits an element.
`reversal` is dated by the day of the appeal, so the claim names that day and
is checked as a dated one (the only primary section amended since, art. 37.07,
is not read by it).

This is the same gap `cases/texcrimapp-1981-young-v-state-2375611` found. It
is a gap in the block's summary of judge-made law, not in the reading of statute
words.

The rule needs a date. *Williams v. State*, 675 S.W.2d 754 (1984)
(`cases/texcrimapp-1984-williams-v-state-1487249`) says *Evans* was overruled in
*Woods v. State*, 653 S.W.2d 1 (Tex. Crim. App. 1982) (on the State's motion for
rehearing), and holds an identical charge not erroneous. So an omitted-element
rule should cover appeals decided while *Evans* stood (this case, *Young*) and
not after *Woods*. *Woods* itself was not read for this note. Suspected block
error; the block is not edited. Not legal advice.

## Update: block revised

`Review` now has `elementOmitted`, and pre-*Almanza* `fundamental` includes it (*Evans*). The formalization sets it, so the analysis above of a failing claim no longer applies.
