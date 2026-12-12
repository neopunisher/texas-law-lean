# Sorrells v. State

- Court: Court of Criminal Appeals of Texas (unanimous)
- Docket: PD-1802-09
- Decided: 22 June 2011
- CourtListener cluster: 2538822
- Block: `TxLaw.Rules.PE.RobberyAndBurglary`

The corpus holds the same opinion again as clusters 2944843 and 2944842; it is
formalized once, here.

## Facts (from the opinion)

Early on 30 January 2005, outside an Austin nightclub, Sorrells told Frances
Reynolds to get off a parked SUV and struck her on the head with a gun in his
hand. When Nathaniel Rice approached, Sorrells turned, pulled back the slide
and asked whether Rice had a problem too; Rice punched him, Sorrells hit Rice
with the gun, and others joined in. Rice's necklace (about $1,000) was missing
right after the assault; a witness saw it on the ground during the assault. It
was later found in Sorrells's jacket, worn by a companion.

## What the court held

The Thirteenth Court of Appeals held the evidence insufficient: the assault had
another motive (to get Reynolds away from the SUV and keep Rice from
interfering), so it could not be found "in the course of committing theft"; it
reformed the judgment to assault by threat. The Court of Criminal Appeals
reversed. A rational juror could find Sorrells took the necklace and that the
assault and theft were simultaneous, and the assault's motive is not an element:

> "may be probative of the nexus element, but it is not itself an element of the offense of robbery"

Results checked:

1. Aggravated robbery (first degree) although the assault had another motive.
2. The court of appeals' result (not aggravated robbery) is rejected.

## Formalization notes

- Governing date: the offense, 30 January 2005.
- The robbery alleged is the threat to Rice under § 29.02(a)(2) with the gun
  (§ 29.03(a)(2)); no injury theory is entered.
- `timing := .duringTheft`: the court's reading of the evidence that the
  necklace left Rice during the assault.
- `intendedToGetOrKeep := true`: the field is the intent to obtain or keep the
  property held when the threat was made, which the taking during the assault
  supports. The assault's other motive (moving Reynolds, keeping Rice off) has no
  field: the block asks no purpose for the violence.
- Law of parties was not reached by the court and is not modelled.

## Analysis

Both claims hold. The words of § 29.02(a), "in the course of committing theft
... and with intent to obtain or maintain control of the property", ask for an
intent about the property and name no purpose for the violence, which is what
*Sorrells* holds. The practice commentary quoted in *Lane* also asks that the
violence be for the purpose of the theft; the block records that as the open
question `violenceForTheTheft`. An earlier description of the field ("what the
violence or threat was for") followed that gloss and was reworded. Not legal
advice.
