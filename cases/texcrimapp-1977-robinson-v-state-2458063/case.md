# Robinson v. State

- Court: Court of Criminal Appeals of Texas; opinion by Onion, P.J.
- Decided: 13 July 1977
- CourtListener cluster: 2458063
- Blocks: `TxLaw.Rules.CR.JuryChargeAndPunishment` (art. 36.19, fundamental error before *Almanza*); `TxLaw.Rules.PE.RobberyAndBurglary` (§§ 29.02, 29.03, to compare the theories)

## Facts (from the opinion)

Two counts of aggravated robbery of two people on 7 March 1975; life on each.
Count one alleged that in the course of committing theft of a billfold and keys
Robinson intentionally and knowingly threatened and placed the complainant in
fear of imminent bodily injury and death by using and exhibiting a pistol. The
court's charge let the jury convict if he intentionally, knowingly or
recklessly caused bodily injury, or threatened, and in so doing caused serious
bodily injury or used a deadly weapon. No objection was made. Only one sentence
was pronounced for the two counts.

## What the court held

The sentence is applied to count one; the appeal on count two is dismissed for
want of a sentence. Count one is reversed: the charge authorized conviction on
every theory under §§ 29.02 and 29.03, not only the one alleged.

> "We conclude that fundamental error is reflected and the conviction based on count one of the indictment must be reversed."

Results checked:

1. The charge reached conduct count one did not allege.
2. Reversal without objection.

## Formalization notes

- The trial date is not given; 1 January 1976 stands in. With no objection it
  does not change the result.
- `convictsOnUnallegedTheory` is not typed in: it is computed by comparing the
  indictment's theory and the charge's theories, as predicates built from the
  robbery block's subdivisions, on one finding (reckless serious injury, no
  threat, no weapon).
- The charge's text is taken from the passage quoting the application paragraph
  and from the court's description of what it authorized.
- Not modelled: the single-sentence defect (§ 3.03) and dismissal of the appeal
  on count two.

Not legal advice.
