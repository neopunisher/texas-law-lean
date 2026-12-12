# Williams v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 10 June 1981 (622 S.W.2d 95); dissent to denial of rehearing 23 September 1981
- CourtListener cluster: 1796934
- Block: `TxLaw.Rules.CR.JuryChargeAndPunishment`

## Facts (from the opinion)

Aggravated robbery in January 1977. The abstract part of the charge said
appropriation is unlawful if without the owner's effective consent; the paragraph
applying the law to the facts set out the elements of theft and did not require
that finding. There was no objection.

## What the court held

Reversed and remanded, following *Evans v. State*:

> "We conclude that the charge in the instant case is fundamentally defective in
> that it did not require the jury to find all of the elements of the offense in
> order to convict."

A dissent would have read the charge as a whole and found it sufficient.

## Formalization notes

- Trial date: not stated; 1977 assumed.
- `abstractOnly := false` (the error is in the application paragraph);
  `convictsOnUnallegedTheory` and `lawNeverApplied` are false for the reason in
  *Evans* (cluster 1732175).
- Not legal advice.

## Analysis

The error claim holds. The result fails: the block gives `some false`. Its
pre-*Almanza* `fundamental` lacks the category both cases apply, an application
paragraph that authorizes conviction without requiring every element. A gap in
the block.

## Update: block revised

`Review` now has `elementOmitted`, and pre-*Almanza* `fundamental` includes it (*Evans*). The formalization sets it, so the analysis above of a failing claim no longer applies.
