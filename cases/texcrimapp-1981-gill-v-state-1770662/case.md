# Gill v. State

- Court: Court of Criminal Appeals of Texas
- Date: 23 December 1981 (on rehearing; panel opinion 28 May 1980), 625 S.W.2d 307, No. 62833
- CourtListener cluster: 1770662

## Facts

An officer saw Gill alone in a parked car holding a syringe. Gill produced an
evidently altered driver's license and tried to get back into the car; officers
restrained him and searched the interior. They seized the license, a syringe with
an unidentified liquid, a marihuana cigarette, a towel, rubbing alcohol, a spoon,
cotton and a briefcase with papers. They asked for the trunk key, did not get it,
had a wrecker driver remove the back seat, and found hydromorphone tablets in the
trunk. No inventory was proved.

## What the court held

The search of the trunk was illegal and art. 38.23 required the tablets to be
kept out. "The finding of a small quantity of suspected contraband in the
passenger compartment of an automobile does not alone amount to probable cause to
search the trunk." Reversed and remanded. The court assumed without deciding that
the earlier seizures were proper.

## Results checked

1. The trial court's refusal to suppress was wrong: the tablets from the trunk
   were excluded by art. 38.23. **Fails** under the block.

## Finding: the block is too coarse on the scope of a vehicle search

`CR.StatementsAndSuppression.justified` takes a `vehicleSearch` as lawful whenever
`sawOrSmelledContraband` holds ("Contraband or evidence seen or smelled in the
vehicle or on the person"). The fact is true here: a marihuana cigarette was
seized from the passenger compartment. So the block answers `excludedOn ... =
false`. The court held that probable cause for the interior does not alone reach
a closed trunk: a trunk search must be justified by facts pointing to the trunk.
The block has no field for which part of the vehicle was searched, so it cannot
give the court's result. The formalization follows the field's docstring and the
claim is left failing.

This is a constitutional holding under art. 38.23 ("in violation of any
provisions of the Constitution or laws"), decided in 1981. Before relying on the
block's answer either way, check what later search cases (such as *United States
v. Ross*, decided in 1982) do to the trunk rule; that was not researched here.
Even under a rule that lets probable cause reach the whole car, the block would
need the officers' probable cause to be for the place searched.

## Formalization notes

- `act := .vehicleSearch`, no warrant, no consent (he did not provide the key).
- `incidentToLawfulArrest := false`: the locked trunk, reached by removing the back
  seat, was not within his reach. The court rejected the State's reliance on the
  arrest.
- `inventory := false`: "no proof that an inventory of the car was in fact
  conducted". `plainView := false`: inside a locked trunk.
- The date of the search is not given. 28 May 1980, the panel opinion, is used as
  the latest it can be. The date matters only to art. 38.23(b) (good faith on a
  warrant, from 1987), and there was no warrant.
- Not tested: the arrest itself. The majority assumed it; only the concurrence
  applied art. 14.01(b).

Not legal advice.

## Block change since the analysis above (December 2026)

The block now asks whether the search went to the trunk (`lockedTrunk := true`),
and before 1 June 1982 does not let a find in the passenger compartment reach it.
The claim holds. Later law is the block's open question `trunkAfterRoss`.
