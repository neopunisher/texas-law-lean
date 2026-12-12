# Saunders v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 25 September 1991 (817 S.W.2d 688)
- CourtListener cluster: 2429203
- Blocks: `TxLaw.Rules.CR.StatementsAndSuppression` (art. 38.14),
  `TxLaw.Rules.CR.JuryChargeAndPunishment` (arts. 36.14, 36.19)

## Facts (from the opinion)

Conspiracy to commit arson of Saunders's own house. James Woodley, who testified
that Saunders asked him to set the fire, had been indicted for the same
conspiracy; the charge against him was dropped for his testimony. No
accomplice-witness instruction was given or requested. The other evidence was
weak. The court of appeals reversed, finding egregious harm.

## What the court decided

Two holdings.

1. The older rule that omission of the instruction is automatically harmful in
   set situations, including when nothing corroborates the accomplice, is
   abandoned: harm is always weighed on the whole record.

> "A formal taxonomy of reversible errors has no place in such a scheme."

2. On this record the omission was egregiously harmful. Affirmed.

## Formalization notes

- `chargedSameOrLesser := true`: Woodley was indicted for the same conspiracy.
- `complaint := none`: no request.
- `accompliceHarm true true`: the court would not say there was no other
  evidence, only that it was exceedingly weak, so the rules leave the degree to
  the court. Its finding of egregious harm is not claimed.
- Trial date: not stated; 1989 stands in.

## Finding (claim fails)

`accompliceHarm false _` gives `some .egregious`: the block says that with no
other evidence the record need not be weighed. Its docstring cites *Saunders*
for this. Part I of *Saunders* holds the opposite. The court listed the
situations of *Gonzales v. State*, the first being an accomplice with no
corroboration, and said that "we are unwilling after Almanza to hold that such
cases must invariably be reversed". The court called them fairly compelling
examples of potentially egregious error, so a finding of egregious harm would
usually follow, but not as a rule. Judges Baird and Maloney dissented from
Part I. Whether a later case restored an automatic answer (for example through
art. 38.14 sufficiency, a separate question) was not checked beyond *Casanova*
(2012), which applies the *Saunders* standard by weighing the record.

Claims marked stale take no date; nothing in the finding turns on an amendment.

Not legal advice.

## Update: block revised

`accompliceHarm false _` now gives `none` (art. 36.19 harm is read from the record; *Saunders*, Part I). The rejected claim agrees, so the finding above no longer applies.
