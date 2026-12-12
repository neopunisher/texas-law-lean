# Duran v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 29 June 1977 (552 S.W.2d 840), causes 53,651 and 53,652
- CourtListener cluster: 2452484
- Block: `TxLaw.Rules.CR.PleasAndWaivers`

## Facts (from the opinion; cause 53,652)

Indictment for possession of heroin on 3 April 1975; trial before the court on
22 October 1975, jury waived. Officers stopped the car Duran was driving and
found a packet of brown powder on the floorboard by the driver's door. That the
powder was heroin, and a chemist's report, came in by stipulation. There was no
written waiver of appearance, confrontation and cross-examination, no written
consent to stipulated testimony and no written approval by the court. An officer
referred to "the heroin" but was not shown qualified to identify a brown powder.

## What the court decided

Cause 53,652 reversed: the stipulation may not be considered and the evidence is
insufficient. (Cause 53,651, a probation revocation where the chemist testified,
affirmed; not formalized.)

> "Since the State did not follow the requirements of Article 1.15, V.A.C.C.P.,
> the stipulation may not be considered and the evidence is insufficient to
> support the convictions."

## Formalization notes

- Governing date: the trial, 22 October 1975.
- Elements used: possessed the substance; the substance was heroin.
- The officers' testimony is counted for possession only; the officer's use of
  the word "heroin" is not counted as identifying it (the court's point that a
  lay officer cannot identify a brown powder is an evidence rule the block does
  not compute, so it is a fact choice here).
- The plea is `pleadingGuilty := false`: the court applies art. 1.15 to pleas of
  not guilty before the court.
- The last claim is the counterfactual that shows the formalities decide it: with
  them met, the same items would be sufficient. It is not a holding.
