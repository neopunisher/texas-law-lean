# Rivera v. State

- Court: Court of Criminal Appeals of Texas (en banc)
- Decided: 20 February 1991
- CourtListener cluster: 2438438
- Block: `TxLaw.Rules.PE.RobberyAndBurglary`

## Facts (from the opinion)

On the night of 26-27 October 1984 an 88-year-old widow who lived alone in her
trailer home in El Paso was killed there. The police concluded the intruder
came in through the bathroom window; the frame was disturbed and parts of it
lay on the bathroom floor. The trailer had been ransacked, a television and her
car were gone, and there was evidence that appellant had both. Appellant was
convicted of capital murder in the course of burglary. The indictment alleged
burglary under § 30.02(a)(3): entry of a habitation without the owner's
effective consent and then committing or attempting to commit theft. The
evidence of what he meant to do when he went in was ambiguous.

## What the court decided

Affirmed. Intent at the time of entry does not matter under (a)(3):

> "appellant’s specific intent upon entry into the habitation is irrelevant to the type of burglary alleged in the indictment."

A rational jury could find the murder was committed while appellant was
burglarizing the house by entering without effective consent and then
committing theft.

Results checked:

1. The facts are burglary under § 30.02(a)(3) with no intent on entry found.
2. They are burglary under the text in force on the day of the offense.

## Formalization notes

- Governing date: the offense, 26 October 1984 (version `v1974` of § 30.02).
- `premises`: an occupied trailer home, so enclosed, used as a dwelling and
  adapted for overnight accommodation.
- `bodyInside`: he was inside the trailer (the attack and the ransacking).
- `consentGiven := false`: entry through the bathroom window at night.
- `intentOnEntry := []`: nothing is found about intent at entry, which is the
  point of the holding.
- `committed`: only the theft the indictment alleged (televisions, car). The
  murder and the sexual attack are left out so the claim tests the theory
  charged.
- Not modelled: the capital murder count. `PE.CapitalMurder` takes "in the
  course of burglary" as an input and has no version for 1984.
