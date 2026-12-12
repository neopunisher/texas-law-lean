# Hobbs v. State

- Court: Court of Criminal Appeals of Texas
- Docket: PD-0570-04 (175 S.W.3d 777)
- Decided: 22 June 2005
- CourtListener cluster: 1369537
- Blocks: `TxLaw.Rules.PE.EvadingArrest`, `TxLaw.Rules.PE.RobberyAndBurglary`

## Facts (from the opinion)

About 10:00 p.m. Hobbs fled in his vehicle from an officer who tried to stop
him, drove into a field, abandoned the vehicle and continued on foot. Police
searched until 2:30 a.m., resumed at 8:30 a.m. and found him hiding in a
woodshed attached to a home, eight miles from the vehicle. A jury convicted him
of felony evading arrest and of burglary of a habitation with intent to commit
felony evading arrest.

## What the court held

Affirmed. The flight by car and then on foot is one continuing offense of
evading arrest, and the vehicle need not still be in use for it to be the felony
when the defendant enters the habitation:

> "This language plainly does not define separate offenses (or "allowable units
> of prosecution") when different means of locomotion are used."

> § 38.04(b)(1) "requires only that a vehicle be used at some time during the
> commission of this offense."

(The second passage quotes the court from "requires only"; the section number
is supplied.) Cochran, J., joined by Price, J., dissented: the intent on
entering the woodshed was only the misdemeanor of evading on foot.

Results checked:

1. The one continuing flight, begun in a vehicle, is felony evading arrest.
2. Entering the woodshed intending to continue it is burglary of a habitation.

## Formalization notes

- **Offense date.** Not stated. 2002 stands in (the court of appeals decided the
  appeal in February 2004).
- **One offense.** Neither block decides the unit of prosecution. The case file
  takes the whole flight as one set of facts (`flight`, a vehicle used), which
  is the court's construction of § 38.04(a). What is tested is that the grade of
  that offense is a felony, and that the burglary rules then turn the entry into
  a burglary. The intent's `felony` field is computed from the evading block's
  grade, not typed in.
- **Prior evading conviction.** The opinion does not say. Footnote 1 quotes
  (b)(1), the state jail felony for an actor with none. A 40-year sentence on
  the evading count, "enhanced by three prior felony convictions", is more than
  a state jail felony so enhanced allows, so the conviction may have been graded
  higher for a reason the opinion does not give. The claims hold with or without
  a prior, and the sentence is not tested.
- **Habitation.** A woodshed attached to a home: `appurtenantToDwelling` (§ 30.01(1)).
- **Entry without consent** and **intent to keep evading** are the jury's
  findings; the court reviewed legal sufficiency.
- `TxLaw.Rules.PE.EvadingArrest` has no dated version, so the evading claims read
  today's text, whose two subsections (b) give this flight a state jail felony
  (V1) or a third degree felony (V2). Both are felonies.
- **Degree of the burglary.** Not stated and not tested. On these facts the
  block gives first degree, because § 30.02(d) makes a habitation burglary
  first degree when the intended felony is other than felony theft, and felony
  evading is such a felony.
- Not legal advice.
