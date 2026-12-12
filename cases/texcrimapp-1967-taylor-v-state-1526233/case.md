# Taylor v. State

- Court: Court of Criminal Appeals of Texas, No. 40336 (421 S.W.2d 403)
- Decided: 14 June 1967; rehearing denied 25 October and 20 December 1967
- CourtListener cluster: 1526233
- Block: `TxLaw.Rules.CR.StatementsAndSuppression`

## Facts (from the opinions)

Highway patrolmen stopped Taylor, in a car with California plates, for passing
in a no-passing zone. He had no licence or identification and said he had been
robbed in El Paso. He drove behind the patrol car to the magistrate's office.
While one patrolman waited for the magistrate, the other, suspecting the car was
stolen, looked in it for something with a name, opened the door and a canvas
bag, found a man in the back seat and rolls of money in wrappers, and then two
pistols. About an hour after the traffic arrest, at the county seat, with Taylor
upstairs, the officers searched the trunk and found marihuana in a coffee can.

## What the court decided

Affirmed. The evidence was lawfully obtained: the searches were incident to the
arrest and, on original submission, also supported by former art. 18.22
(officers' duty to seize property reasonably suspected to be stolen). On
rehearing, the Court held the search at the county seat a continuation of the
one begun at Waskom.

> "Under such circumstances the search at Marshall occurred substantially contemporaneous with and incidental to the arrest at Waskom itself."

Results checked:

1. The first entry into the car, to find its owner, was lawful.
2. The later trunk search, which found the marihuana, was lawful.

## Formalization notes

- Governing date: the search. The opinion gives no date; trial was under the
  1965 Code, so 1 June 1966 stands in.
- `incidentToLawfulArrest := false` for both: the field means a search within
  the arrested person's reach, and Taylor was inside the magistrate's office and
  later upstairs at the courthouse. The court's "incidental to the arrest" is
  not put in as a fact.
- `specificFacts := true` for the first entry: no licence, no identification, a
  doubtful account.
- `sawOrSmelledContraband := true` for the trunk search: money in bank wrappers
  and two pistols had been seen in the car. Nothing suggested narcotics.

## Analysis

Claim 1 fails: `excludedOn` excludes. The court upheld the entry as incident to
a traffic arrest and as authorized by former art. 18.22. The block has neither.
`justified` for `.vehicleSearch` follows today's search-incident rule (reach;
*Arizona v. Gant*, 2009) and applies it to 1966, before *Chimel v. California*
(1969) narrowed the doctrine; and it has no ground for a warrantless vehicle
search on suspicion or probable cause that the car is stolen, except seeing or
smelling contraband or evidence. The difference is in the **block** (search
doctrine is not dated, and former art. 18.22 is missing), not in the facts.
Under later law the court's answer on the first entry would be doubtful.

Claim 2 holds, but on a ground the court did not use (evidence seen in the
car), and it takes the first entry as lawful.

## Block change since the analysis above (December 2026)

The block now has the ground of art. 18.16 (former art. 18.22), which the court
relied on: reasonable ground to believe the property stolen (`seizedAsStolen`).
Both claims hold. Whether that article reaches opening the car is the block's
open question `stolenPropertySearch`. Search incident to arrest before *Chimel*
is still not dated.
