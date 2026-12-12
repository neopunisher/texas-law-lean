# Brown v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 14 April 1976 (535 S.W.2d 641)
- CourtListener cluster: 1515797
- Block: `TxLaw.Rules.PE.RobberyAndBurglary`

## Facts (from the opinion)

Brown took money and a loaded pistol from a desk drawer while the complaining
witness's back was turned. The witness followed him outside the store, where he
was preparing to get into his car and flee, and Brown there assaulted the
witness. The opinion does not describe the assault further; in discussing jury
argument it notes that Brown had denied threatening the witness with a pistol.
The offense date is not given; it was after 1 January 1974.

## What the court held

Robbery no longer requires that the violence come before the taking: an assault
in immediate flight after the theft completes the offense. Affirmed (conviction
for aggravated robbery).

> "Hence, all the elements of the offense of robbery have been shown."

Results checked:

1. Robbery (§ 29.02) by an assault after the theft, in immediate flight.

## Formalization notes

- Governing date: 1 January 1974 stands in for the unstated offense date;
  § 29.02 reads the same in every version.
- `timing := .immediateFlight` is how the court characterised the moment (he was
  outside, about to get in his car and flee). The block takes it as an input, so
  the claim tests the rule that violence after the taking suffices, not the
  characterisation.
- The assault is formalized as a threat (`threatened`, `threatMental :=
  .intentional`), from the passage on the pistol. Had it been a blow causing
  injury, (a)(1) would give the same robbery result.
- Aggravation is not claimed: the ground decided was only whether there was a
  robbery, and the opinion does not say how the pistol was used.
- Not modelled: jury argument, enhancement, ownership allegation.
- Not legal advice.
