# Powell v. State

- Court: Court of Criminal Appeals of Texas (unanimous)
- Decided: 12 April 2006 (reported with pages *504–*508)
- CourtListener cluster: 1870668
- Blocks: `TxLaw.Rules.PE.CulpabilityAndParties`, `TxLaw.Rules.PE.RobberyAndBurglary`

## Facts (from the opinion)

In July 2002 the complainant took lunch to her husband and, about fifteen
minutes later, came home to find her house burglarized: property stacked near
the door, her husband's wallet gone, an unfamiliar truck in the driveway. While
she called the police appellant approached her, offered to explain, abused her
and drove off in the truck. He was later found running to the truck with its
keys; the wallet lay discarded along his path; a pawn ticket in the truck bore
the name of Pete Perez, who pleaded guilty to the same burglary. Nothing showed
that appellant himself went inside. The indictment charged burglary of a
habitation; the jury charge allowed conviction alone or as a party.

## What the court decided

The court of appeals held the evidence legally insufficient, among other things
because appellant was not shown to have entered. The Court of Criminal Appeals
reversed and remanded: a party to a burglary need not enter, and the
circumstantial evidence, taken together, supported a finding of guilt as a
party.

> "This interpretation is supported by neither the statutory language of Tex.
> Penal Code § 7.01 nor the case law of this Court."

Results checked:

1. Appellant is a party though he did not himself enter (§§ 7.01(a), 7.02(a)(2)).
2. The court of appeals' requirement of personal entry is rejected.
3. No allegation that he was a party was needed (§ 7.01(c)).
4. The offense is burglary of a habitation, second degree (§ 30.02(c)(2)).

## Formalization notes

- Governing date: the offense, July 2002. The day is not given; 1 July 2002 stands in.
- **What is and is not tested.** The court decided two things: entry by the
  party is not required (tested: `ownConduct := false`, and the block still makes
  him a party through complicity), and the evidence was sufficient (not tested:
  no block reviews sufficiency). That he aided and that he wanted the burglary
  committed (`acts := [.aided]`, `wantedOffense := true`) are the jury's
  findings from circumstantial evidence, entered as findings. They are not
  proved here.
- `bodyInside := true` is the entry by whoever went in; the block's burglary
  facts state the conduct the defendant is responsible for, his own or a party's.
- The 28-year sentence implies punishment enhancement, not modelled.
