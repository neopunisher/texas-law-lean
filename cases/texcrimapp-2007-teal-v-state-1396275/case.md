# Teal v. State

- Court: Court of Criminal Appeals of Texas
- Docket: PD-0689-06
- Decided: 7 March 2007 (230 S.W.3d 172)
- CourtListener cluster: 1396275
- Block: `TxLaw.Rules.CR.PleasAndWaivers`

The sample also holds the slip opinion of the same decision as cluster 2939374;
it is triaged as a duplicate, not formalized twice.

## Facts (from the opinion)

Indicted in district court for hindering apprehension (events of 8 June 2004).
The indictment did not allege that Teal knew the man he hid was a felony
fugitive, one of the two mental states that make the offense a felony. He
objected right after the jury was empaneled. The Court of Appeals held on its
own motion that the indictment alleged only a misdemeanor and never vested the
district court with jurisdiction.

## What the court decided

The indictment sufficed to vest jurisdiction, and the objection came too late.
Judgment of the Court of Appeals vacated and remanded.

> "Appellant did not object to the substance of the indictment until right after the jury had been empaneled."

## Formalization notes

- `presented` (mid-2004) and the trial day (2005) are stand-ins: the opinion
  gives neither. Only their order and the 1985 cutoff matter.
- `objected := some trialDay`: the day the jury was empaneled.
- Block limit: `isChargingInstrument` asks only for a person and an identifiable
  penal provision. *Teal*'s test goes one step further: the face of the
  indictment must show an offense within the trial court's subject-matter
  jurisdiction ("intends to charge a felony or other offense for which a district
  court has jurisdiction", 230 S.W.3d at 181). The block has no field for that.
  It does not change this result.

## Block review (later)

The analysis above describes the block before this review. The block limit noted above is gone: `Charging.showsCourtJurisdiction` (default true) is now part of `isChargingInstrument`.
