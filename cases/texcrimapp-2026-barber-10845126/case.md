# State v. Barber

- Court: Court of Criminal Appeals of Texas
- Docket: PD-0510-25
- Decided: 16 April 2026
- CourtListener cluster: 10845126
- Block: `TxLaw.Rules.CR.AppealsArrestAndStrikes` (art. 14.01)

## Facts (from the opinion)

A witness saw Barber drink at a bar in Liberty County, drive off and strike
another vehicle, about 7:20 p.m. on 31 October 2022. The other driver died.
Barber was taken by ambulance to a hospital in Harris County. A Dayton police
officer, Ibarra, arrived at the scene 40 minutes after the crash, interviewed
the witness, obtained a blood search warrant and executed it in Harris County.
The record does not show that the officer observed Barber at the hospital.
Under art. 18.067 as then written he could execute the warrant there only if he
could arrest Barber without a warrant there.

## What the court decided

The Ninth Court of Appeals, following State v. Woodard, held the offense was
committed within the officer's presence or view. The Court of Criminal Appeals
disavowed that reading of Woodard, reversed and remanded:

> "We now conclude that, to the extent Woodard construed the “presence or view” requirement, the decision was obviously wrong, and we now disavow it."

The questions it answered "no" were whether a DWI or intoxication-manslaughter
offense occurs in the presence or view of an officer who arrives 40 minutes
after the crash, and likewise public intoxication.

Results checked:

1. Intoxication manslaughter: not in presence or view; art. 14.01 gives no
   authority to arrest.
2. DWI and public intoxication: the same.
3. Rejected: art. 14.01 authorized the arrest.

## Formalization notes

- `perceived := .nothingItself`: the officer saw nothing of the conduct and
  arrived afterwards. This is the fact the opinion states; the block then
  decides whether that is "in his presence or within his view".
- `violence := false`; `stillGoingOn := false` (Barber had stopped driving and
  was in hospital).
- Grades: intoxication manslaughter second degree, DWI Class B, public
  intoxication Class C.
- Not modelled: arts. 14.03 and 18.067 (where a warrant may be executed) and the
  art. 38.23 questions left to the court of appeals.
