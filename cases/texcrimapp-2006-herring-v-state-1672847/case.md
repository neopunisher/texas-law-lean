# Herring v. State

- Court: Court of Criminal Appeals of Texas
- Docket: PD-0476-05
- Decided: 27 September 2006 (202 S.W.3d 764)
- CourtListener cluster: 1672847
- Block: `TxLaw.Rules.PE.RobberyAndBurglary`

## Facts (from the opinion)

On a Saturday in December 2002 Herring kicked in Michael Jones's front door,
said he had a knife and was going to take Jones's money or kill him, held him
face down, tied him up, took over $700 from his wallet and left. Jones never
saw or felt a knife but was "pretty sure he had one". Herring's confession did
not mention a knife.

## What the court held

The Tenth Court of Appeals held the evidence insufficient that Herring used or
exhibited a deadly weapon and rendered a conviction for robbery. The Court of
Criminal Appeals reversed and reinstated the aggravated robbery conviction:

> "Herring’s admission that he possessed the knife, coupled with his threat to kill and his taking of the money, is legally sufficient evidence of use."

Results checked:

1. Aggravated robbery (first degree felony).
2. The court of appeals' result (robbery, second degree) is rejected.

## Formalization notes

- Governing date: the offense. The opinion gives only "a Saturday in December,
  2002"; 7 December 2002 stands in. No section read here changed that month.
- `possessed := true`: the court held the statement and the threat support a
  finding of possession. `spokenOf := true`, `shown := false`,
  `wielded := false`.
- `capableAsUsed := true`: whether the knife was a deadly weapon was not raised
  below and was not decided; the opinion repeats that objects used to threaten
  deadly force are deadly weapons, and Herring threatened to kill.
- The block names *Herring* as a source of its reading of "uses or exhibits"
  (`CaseLaw.usesOrExhibits`), so agreement here is a regression check of that
  reading, not an independent confirmation.
- The break-in is not charged as burglary; no claim is made for it.
