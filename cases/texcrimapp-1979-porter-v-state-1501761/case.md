# Porter v. State

- Court: Court of Criminal Appeals of Texas
- Docket: 59794
- Decided: 21 November 1979; rehearing denied 15 October 1980 (605 S.W.2d 553)
- CourtListener cluster: 1501761
- Block: `TxLaw.Rules.CR.JuryChargeAndPunishment`

## Facts (from the opinion)

Aggravated robbery, 31 May 1977. The indictment alleged that Porter
intentionally and knowingly caused serious bodily injury. The charge defined
the offense with those mental states, but the paragraph applying the law to the
facts left them out. There was no objection (the dissent says so).

## What the court decided

Reversed and remanded.

> "The charge failed to include the required culpable mental state of "knowingly" or "intentionally.""

The dissent from the denial of rehearing would have affirmed on the whole
record.

## Formalization notes

- `lawNeverApplied := false`: the charge did apply the law to the facts,
  leaving out one element.
- `convictsOnUnallegedTheory := false`: the field speaks of a theory the
  indictment does not allege, such as another manner or means (*Cleland*,
  *Sandig*). Porter's charge added none; it dropped an element.
- `complaint := none`.
- Trial date: not stated; 1978 stands in.

## Finding (claim fails)

The rules give `some false`: before *Almanza*, an unobjected error presents
nothing unless it is fundamental, and `fundamental` knows two kinds, an
unalleged theory and a charge that never applies the law. The court reversed
for a third: the application paragraph omitted a required culpable mental
state ("Such an omission is fatal", citing *Mendoza*, *West*, *Windham* and
others). This is a gap in the block's case-law list, not in art. 36.19's words.
The claim would pass if the omission were read as letting the jury convict on
an unalleged theory (reckless or accidental injury). That reading was not used,
because the opinion does not put it that way. The dissent argues the opposite
line of older cases, so the rule was contested when decided.

Not legal advice.

The error claim is marked stale only because `isError` takes no date.
The same gap is recorded in `texcrimapp-1978-bradley-v-state-2439735`,
`texcrimapp-1981-young-v-state-2375611` and `texcrimapp-1982-hill-v-state-2418946`.

## Update: block revised

`Review` now has `elementOmitted`, and pre-*Almanza* `fundamental` includes it (*Evans*). The formalization sets it, so the analysis above of a failing claim no longer applies.
