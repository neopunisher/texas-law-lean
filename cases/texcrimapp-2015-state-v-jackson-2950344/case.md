# State v. Jackson

- Court: Court of Criminal Appeals of Texas
- Docket: PD-0823-14
- Decided: 1 July 2015
- CourtListener cluster: 2950344
- Blocks: `TxLaw.Rules.CR.StatementsAndSuppression`

## Facts (from the opinion)

An investigator got a district judge's order under art. 18.21 § 14, on
reasonable suspicion, and put a GPS tracker on Jackson's car on 6 December 2011.
On 12 December he followed the car to and from Mesquite. On the way back,
officers confirmed by pacing and radar that Jackson was speeding and stopped
him. He consented to a search that found methamphetamine and later confessed
in a recorded interview. The tracking was a search without a warrant (*United
States v. Jones*, decided after the order), which the State did not contest.

## What the court decided

The trial court and court of appeals suppressed the drugs and confession. The
Court of Criminal Appeals reversed: the speeding was an intervening
circumstance, the misconduct was not flagrant, and the taint had dissipated.

> "Both the second and third Brown factors favor the conclusion that the taint
> of the unconstitutional GPS tracking device search had dissipated by the time
> Appellee consented to the search of his vehicle and confessed"

Results checked:

1. The tracking itself was an unlawful search.
2. The drugs and confession, after the intervening speeding, are not excluded.
3. Rejected (court of appeals): they are excluded.

## Formalization notes

- Governing date: the stop, 12 December 2011.
- The evidence is traced to the illegality that led to it: `act := .vehicleSearch`
  is the GPS installation and monitoring of the car. No warrant: the order was
  made on reasonable suspicion, not probable cause.
- The consent is deliberately not put in the fact value. It would by itself make
  a vehicle search justified and hide the attenuation question. That the consent
  was voluntary was agreed.
- `interveningEvent := true`: Jackson's own speeding, which the field docstring
  lists ("a new offense by the accused"). The court of appeals refused to count
  it because it was seen while the search went on.
- `flagrantMisconduct := false`: the officer followed the statute before *Jones*
  and had no reason to think it unlawful.
- Temporal proximity (the first *Brown* factor) has no field; with an
  intervening circumstance the court gave it less weight.
