# Morr v. State

- Court: Court of Criminal Appeals of Texas (en banc), on State's motion for rehearing
- Docket: 61327
- Decided: 21 April 1982 (631 S.W.2d 517)
- CourtListener cluster: 1659874
- Block: `TxLaw.Rules.CR.StatementsAndSuppression`

## Facts (from the opinion)

An officer testified that he stopped Morr for driving too slowly (below the
45 miles per hour minimum) and weaving on a Dallas freeway. Morr had no valid
driver's license, was arrested, and a search of the passenger compartment
found a bomb. Before the jury Morr testified that he was going 50 miles per
hour, and his passenger testified that the car had not been weaving. Morr
asked for a jury charge under art. 38.23; the trial court refused it.

## What the court held

The refusal was error. The State's motion for rehearing was denied and the
judgment reversed.

> "if the jury believed the facts as testified to by the defense witness, the officers would not have been justified in stopping the car."

Results checked:

1. On the officer's account the fruits of the stop are not excluded.
2. On the defense account they are excluded.
3. Because the two differ and the fact was contested by evidence, the jury had
   to be instructed.

## Formalization notes

- The stop date is not in the opinion; 1 January 1978 stands in. Art. 38.23(b)
  (good faith, 1987) did not yet exist, and there was no warrant in any event.
- The officer's account is `sawTrafficViolation := true` (driving under the
  minimum speed and weaving). The defense account leaves it `false`.
- The bomb is modelled as evidence got by the stop (`act := .stop`). The later
  license arrest and vehicle search, and whether Texas law then allowed such a
  search incident to a traffic arrest (Roberts, J., concurring), were not
  decided by the court and are not checked.
- Not legal advice.
