# Smith v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 2 February 2011 (Keasler; 332 S.W.3d 425)
- CourtListener cluster: 2272633
- Block: `TxLaw.Rules.CR.StatementsAndSuppression` (art. 38.14)

## Facts (from the opinion)

Sherry Smith was convicted of the capital murder of her husband and
father-in-law, shot in their beds in December 2002. Her ex-husband Daniel
Gardner testified; he had been charged with the murders, the charge was
dismissed, and he pleaded to other offenses in exchange for testifying. The
other evidence: her remarks that she married for money and would be "set up"
when the men died; hidden credit card debt; growing hostility to both; her
presence at the house with them until she left about 4 a.m.; her demeanor and
remarks afterwards; the household's guns missing, one found in Gardner's room,
and her apparent help in selling it.

## What the court held

Reversed the court of appeals' acquittal. The trial court did not err in
refusing to instruct that Gardner was an accomplice as a matter of law (the
record did not show the dismissal was in exchange for his testimony), and the
other evidence, taken together, tends to connect her with the murders.

> "the cumulative force of the non-accomplice evidence, giving proper deference to the jury’s resolution of the facts, tends to connect Sherry to the murders"

Results checked: the corroboration holding; the court of appeals' result
rejected.

## Formalization notes

- Items: the wills, remarks and debt are `motiveOrOpportunity`; her presence at
  the house in the window of the deaths is `presentNearScene` (from her own
  account and her daughter's; the court speaks of motive and opportunity); her
  demeanor, remarks and help in disposing of a household gun are
  `suspiciousConduct`; the deaths are `offenseOccurred`. The gun was not found
  with her, so it is not `fruitsOrWeapon`.
- The result depends on `presentNearScene`: without it the block has no branch
  for motive plus conduct, though the court's list of what connects her stresses
  attitude and the guns more than presence.
- Gardner's status is not claimed. `chargedSameOrLesser` reads "even if the
  charge was later dropped for the testimony"; whether the dismissal was shown
  to be for the testimony is the very question, and the field would have to be
  filled with the answer.

Not legal advice.
