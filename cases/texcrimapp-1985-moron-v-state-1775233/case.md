# Moron v. State

- Court: Court of Criminal Appeals of Texas (en banc)
- Decided: 6 November 1985
- CourtListener cluster: 1775233
- Block: `TxLaw.Rules.CR.StatementsAndSuppression` (§ 7, art. 38.14)

## Facts (from the opinion)

Joe Moron ran a construction business; his father Frank worked for him. On
about 1 February 1979 Frank went to Hurst Lumber with one of Joe's trucks to
collect cement. A Hurst employee loaded far more sacks than were to leave;
Frank signed an invoice saying he took ten, and drove off with 48. Sheriff's
deputies watching the yard photographed it. Joe was teaching school at the
time. Hurst employee Garcia testified that he often let Joe take cement, that
Joe asked him that day to steal some, and that Joe paid him $100 that evening.
A second employee, Fulgum, also testified as an accomplice. Juan Valdez
testified to the Morons' part in other thefts, not this one. Both Morons were
convicted of misdemeanor theft.

## What the court held

Frank's conviction affirmed: the evidence was sufficient without the
accomplices. Joe's reversed and an acquittal ordered: apart from the accomplice
testimony nothing tended to connect him with the theft.

> "The fact that one of Joe’s trucks was used in the commission of the theft, or
> the fact that Joe might have in the past driven the truck, is not a
> suspicious circumstance."

Results checked:

1. Garcia is an accomplice as a matter of law, whose testimony needs corroboration.
2. The other evidence does not tend to connect Joe; his conviction cannot stand.
3. Fulgum, another accomplice, adds nothing.
4. The other evidence connects Frank.
5. The court of appeals (truck and photographs corroborate Garcia as to Joe) is
   rejected.

## Formalization notes

- Art. 38.14 has not changed since 1965.
- Garcia: by his own account he acted to carry out the theft and meant it to
  happen (`affirmativeAct`, `sharedIntent`), not disputed. That he was charged
  with this theft is not stated as to him, so `chargedSameOrLesser` is left off.
- Evidence against Joe apart from accomplices: that a theft happened
  (`offenseOccurred`); his truck, his father's work for him and his past use of
  the truck, and Valdez's account of other thefts (`associationOnly`); his
  construction business, which used cement (`motiveOrOpportunity`).
- Judgment to verify: the opinion says it "may be true" that the sacks ended up
  at a site of Joe's company, but that nothing apart from the accomplices showed
  Joe saw or possessed them. It is not coded as `fruitsOrWeapon` (stolen
  property found with him). Coded that way the block would find corroboration.
- Evidence against Frank: deputies saw and photographed him taking the load
  (`eyewitness`).
- Not modelled: whether the evidence is sufficient to convict apart from
  art. 38.14; § 31.03(c)(2).
