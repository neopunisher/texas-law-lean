# Autran v. State

- Court: Court of Criminal Appeals of Texas (en banc)
- Docket: 869-92 (887 S.W.2d 31)
- Decided: 21 September 1994
- CourtListener cluster: 1756868
- Block: `TxLaw.Rules.CR.StatementsAndSuppression` (art. 38.23)

## Facts (from the opinion)

On 2 October 1989 a deputy stopped Autran for failing to drive within a single
lane, looked in the car and the trunk with his permission, and arrested him for
the lane offense. Following the sheriff's department's established policy the
officers inventoried the car. During a final inventory they found cocaine in a
closed plastic key box under the driver's seat. The court of appeals found the
inventory procedures clearly defined and followed.

## What the court decided

The Ninth Court of Appeals upheld the denial of suppression. The CCA reversed
and remanded. The lead opinion (Baird, J.) held:

> "we hold that art. I, § 9 provides a privacy interest in closed containers"

which, it went on, the general policy considerations underlying an inventory do
not overcome.

That ground did not command a majority: Clinton, J., joined only the judgment;
Campbell, J., and Maloney, J. (joined by Meyers, J.), would have reversed under
the Fourth Amendment; McCormick, P.J., dissented. The judgment is that the
inventory did not justify opening the container.

Results checked:

1. The cocaine in the key box is excluded under art. 38.23.
2. Rejected: it is not excluded (court of appeals).

## Formalization notes

- Governing date: the search, 2 October 1989.
- `act := .vehicleSearch`, `inventory := true`: the field's words are "Inventory
  of a lawfully impounded vehicle under department procedure", which the court
  of appeals found. Setting it `false` would put the holding into the facts.
- `consent := false`: the permission was to look into the car and trunk at the
  roadside, not to open the box at the later inventory.
- `sawTrafficViolation := true` (the lane offense justified the stop). Not
  modelled as search incident to arrest: the State relied on the inventory.

## Finding: both claims fail

The block's `justified` lets `e.inventory` justify any vehicle search, so
`violation` is false and nothing is excluded: it gives the court of appeals'
answer. Art. 38.23(a) excludes evidence "obtained by an officer or other person
in violation of any provisions of the Constitution or laws"; whether this
search violated either is a matter of case law, and the block's rule has no fact
for a closed or locked container and no treatment of *Autran* (or of *Florida v.
Wells*, 495 U.S. 1, which the concurring judges relied on and which asks for a
policy covering containers). The formalization is faithful to the field as
documented, and the statute does not decide the point, so the claims are left
failing and not marked disputed. A possible repair is a `closedContainer` fact
read with the two grounds; how far the plurality's art. I, § 9 ground binds
should be recorded as an open question.

## Block change since the analysis above (December 2026)

The block now takes `closedContainer`, and an inventory does not justify opening
one. Both claims hold, on the plurality's reading; see the block's open question
`inventoryContainers`.
