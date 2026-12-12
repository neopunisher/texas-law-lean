# Williams v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 17 June 1931
- CourtListener cluster: 4210230
- Block: `TxLaw.Rules.CR.StatementsAndSuppression` (art. 38.23; then art. 727a, C.C.P. 1925)

## Facts (from the opinion)

About eleven at night a police chief and another officer saw appellant's car
parked with three passengers; one officer remarked that it was loaded. It drove
off, and they followed and headed it off; appellant began to back up. They asked
where he lived and who had the key, and one officer walked to the back, raised it
and nodded. The other then asked how much he had, and appellant answered thirty
gallons of whisky. They arrested him and searched the car again at the jail. They
had no warrant.

## What the court decided

Reversed and remanded: the officers acted on bare suspicion, the search was
without probable cause, and the admission made after the officer had seen into
the car added nothing and was attributed to the illegal search. A concurrence
agreed; a dissent would have held the bill of exception too general.

> "the result of an unauthorized search and is therefore inadmissible"

## Formalization notes

- The opinion gives no date for the offense. The decision date stands in; any day
  before 1 September 1987 gives the same result.
- One `Evidence` item: the discovery of the whisky by raising the back of the car.
  No consent, nothing seen or smelled first, and the arrest came after.
- That the later admission is the fruit of the search is not modelled as a
  separate item, and the dissent's point about the bill of exception (error
  preservation) is not modelled.
- Probable cause is not a field of the block for a vehicle search: the block
  excludes because none of its listed grounds is present. It does not weigh the
  officers' grounds for suspicion, which was the court's question.

## Block change since the analysis above (December 2026)

`Evidence` now has `probableCause` for a vehicle search. It is false here, on the
court's finding of bare suspicion, and the results are unchanged.
