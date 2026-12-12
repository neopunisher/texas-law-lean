# Bienati v. Cloister Holdings, LLC

- Court: Supreme Court of Texas
- Docket: 23-0223
- Decided: 7 June 2024 (per curiam)
- CourtListener cluster: 9518706
- Block: `TxLaw.Rules.CP.AppellateJurisdiction`

## Facts (from the opinion)

The trial court granted Cloister a temporary injunction against board members
of Holy Kombucha. They appealed under § 51.014(a)(4). While the appeal was
pending the trial court abated the case until the court of appeals ruled or
until January 2023. The Dallas Court of Appeals dismissed the appeal, holding
that delaying the trial made any ruling advisory.

## What the court held

The court of appeals had jurisdiction; delay of the trial does not take it
away. Reversed and remanded.

> "We hold that the court of appeals had jurisdiction over the enjoined board members’ interlocutory appeal of the temporary injunction despite the trial court’s abatement of proceedings."

## Formalization notes

- Governing date: the day the injunction was signed, not stated; 2022 assumed.
  The trial court is not named; `.district` assumed.
- The contested question (does abating the trial make the appeal advisory?) is
  about justiciability, which the block does not model: it has no field for
  delay. The claims test only what the court applied on the way: an order
  granting a temporary injunction is appealable under (a)(4), and that appeal
  does not stay the trial. A weak test of the dispute itself.

Not legal advice.
