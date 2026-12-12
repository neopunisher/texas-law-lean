# Lucas v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 14 June 1972 (Davis, Commissioner; Douglas, J., concurring; Onion, P.J., dissenting)
- CourtListener cluster: 5215382
- Block: `TxLaw.Rules.CR.StatementsAndSuppression` (art. 38.14)

## Facts (from the opinion)

Theft from a Fort Worth department store on the night of 14 September 1970.
Aurelious Singleton testified that he and an employee took cigarettes and spark
plugs and that Lucas planned it and drove. The other evidence: the manager had
locked Singleton in the store that night; the next afternoon San Antonio police
stopped Singleton's car with Lucas in the front seat, and found spark plugs
with the store's tags in a bag on the back seat and about two hundred more in
the trunk.

## What the court held

Affirmed: the other evidence tends to connect Lucas with the theft.

> "We find the evidence sufficient to corroborate the testimony of accomplice."

Result checked: the conviction may rest on Singleton's testimony.

## Formalization notes

- Singleton: took the goods (`affirmativeAct`, `sharedIntent`).
- Items: the stolen goods found in the car in which Lucas rode are
  `fruitsOrWeapon` ("found with him"). This is the judgment on which the result
  turns: the car and the goods were claimed by Singleton, and the dissent would
  hold the evidence insufficient. The arrest in Singleton's company the next
  afternoon is `associationOnly`; placing Singleton in the store is
  `offenseOccurred` as to Lucas.

## Stale marks

The checker marks 2 of 2 claims stale because the block also reads
arts. 38.22 and 38.23, amended after the governing date, and these claims use no
dated rule (art. 38.14 has none). Those amendments do not touch art. 38.14,
which the block says is unchanged since 1965, so the marks are not findings.

Not legal advice.
