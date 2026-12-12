# Woods v. State

- Court: Court of Criminal Appeals of Texas
- Docket: 62427
- Decided: 24 November 1982; State's motion for rehearing granted and judgment affirmed 6 July 1983 (653 S.W.2d 1)
- CourtListener cluster: 1799822
- Block: `TxLaw.Rules.PE.RobberyAndBurglary`

## Facts (from the opinion)

On 13 June 1977 Fred Cox was servicing vending machines at a store. Drewhart
Rice shoved a gun into Cox's side, said "This is a holdup", told him to get in
the truck, and as Cox fell said it was a gun and threatened to kill him. Rice
took Cox's wallet with about $532 and ran to a car driven by Woods. Cox
testified on cross-examination that he did not see the gun. Woods later fired
at a pursuing officer; a .38 pistol was found near Rice and a .22 in the car.
The jury was charged on the law of parties.

## What the court held

The evidence was sufficient that the robbery was committed by using and
exhibiting a pistol, although Cox did not see it:

> "under the facts, it was sufficient to show that the robbery was committed by using and exhibiting a pistol"

On original submission the court reversed for a charge error (the charge did
not require a finding that the taking was without effective consent). On the
State's rehearing it held that consent is not a disputed issue when the owner
is intentionally or knowingly threatened in the course of the taking, and
affirmed the aggravated robbery conviction.

Results checked:

1. Aggravated robbery under the text in force on 13 June 1977.
2. First degree felony.

## Formalization notes

- Governing date: the offense, 13 June 1977.
- The pistol was Rice's; Woods was convicted as a party. The block takes the
  conduct the defendant is criminally responsible for, so Rice's acts are the
  facts. Party liability is not computed.
- `shown := false` (Cox did not see the gun). `wielded := true` (shoved into
  his side) and `spokenOf := true` (Rice said it was a gun).
- `firearm := true`: the court treated it as a pistol.
- `threatMental := .intentional`: the indictment alleged "intentionally and
  knowingly".
- `ownerConsented := false`. The rehearing holding on consent is about what a
  jury charge must require; the block's field already means effective consent,
  so it neither tests nor contradicts that holding. No claim is made for it.
- The charge-error rulings are not modelled.
