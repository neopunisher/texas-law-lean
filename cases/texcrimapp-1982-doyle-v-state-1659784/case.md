# Doyle v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 28 April 1982 (631 S.W.2d 732)
- CourtListener cluster: 1659784
- Block: `TxLaw.Rules.CR.JuryChargeAndPunishment`

## Facts (from the opinion)

Doyle was convicted of possession of a firearm by a felon. The indictment alleged
that he "knowingly and intentionally" possessed it. The paragraph of the charge
applying the law to the facts left out any culpable mental state (the abstract
definition of possession mentioned knowledge). He made no objection; the court
noticed the error itself.

## What the court decided

Reversed (panel, and on the State's motion for rehearing): omitting an element
from the application paragraph is fundamental error.

> "The charge is therefore fundamentally defective, which causes us to sustain the decision rendered by a panel of the Court."

## Formalization notes

- `complaint := none`.
- `lawNeverApplied := false`: there was an application paragraph; it was
  incomplete.
- `convictsOnUnallegedTheory := false`: the theory applied is the indictment's,
  with an element missing. The court's ground is omission of an element, not
  submission of an unalleged theory. Reading the field as "a conviction with no
  mental state is a theory not alleged" would make the claim pass; that reading
  was not taken, since it would pick the field to get the answer.
- Offense and trial dates are not stated; the docket (No. 59065) places the
  trial in the late 1970s. 1977 and 1978 stand in.
- The first claim is marked *stale* only because `isError` takes no date; the
  failing second claim is dated.

Not legal advice.

## Analysis

**The second claim fails: a finding against the block.** `fundamental` has two
categories, a conviction on an unalleged theory and a charge that never applies
the law to the facts. Doyle applies a third: an application paragraph that
omits an essential element (citing *Cumbie* (1978) and *West* (1978)).
*Almanza*, as quoted in *Posey*, names the same category ("omission of an entire
element from the application paragraph"). On these facts `reversal` gives
`some false` where the court reversed. The statute (art. 36.19) reverses when
"the defendant has not had a fair and impartial trial"; the gap is in the
block's summary of the case law, not in the statute's words. `Review` needs a
field such as `elementOmittedFromApplication` in `fundamental`.

## Update: block revised

`Review` now has `elementOmitted`, and pre-*Almanza* `fundamental` includes it (*Evans*). The formalization sets it, so the analysis above of a failing claim no longer applies.
