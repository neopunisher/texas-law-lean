# Alba v. State

- Court: Court of Criminal Appeals of Texas (en banc)
- Decided: 28 June 1995
- CourtListener cluster: 1516801
- Block: `TxLaw.Rules.PE.RobberyAndBurglary`

## Facts (from the opinion)

On the night of 5 August 1991 appellant came to the apartment of Gail Webb and
Bob Donoho, where his wife was. They tried to shut the door on him; he fired a
pistol into the door and forced his way in. He shot his wife, who died, then
shot Webb six times (she survived) and fired at Donoho, missing. He was
convicted of capital murder in the course of burglary of Donoho's habitation.

## What the court decided

Affirmed. Appellant argued the State "bootstrapped" by using his wife's killing
both as the murder and as an element of the burglary. The court held that the
burglary had separate felonies of its own:

> "Appellant committed two completely separate felonies of attempted murder after forcing his way into the apartment."

So there was no need to use the wife's murder as an element of the burglary.

Results checked:

1. The entry and the two attempted murders are burglary of a habitation without
   counting the wife's murder.

## Formalization notes

- Governing date: the offense, 5 August 1991 (version `v1974` of § 30.02).
- `premises`: an apartment lived in, so a habitation.
- `consentGiven := false`: he forced his way in by gunfire.
- `committed`: the two attempted murders (of Webb and of Donoho), each a felony
  and an assault. The wife's murder is left out on purpose: that is what the
  holding says can be done.
- `intentOnEntry := []`: the opinion quotes § 30.02(a)(1) but finds no
  particular intent at entry, so the claim rests on (a)(3).
- Under the 1991 text "or an assault" was not yet in § 30.02(a); the attempted
  murders count because they are felonies.
- Not modelled: the capital murder count (`PE.CapitalMurder` has no version for
  1991) and the constitutional narrowing argument.
