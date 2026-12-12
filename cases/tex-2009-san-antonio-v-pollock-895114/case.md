# City of San Antonio v. Pollock

- Court: Supreme Court of Texas
- Decided: 1 May 2009 (284 S.W.3d 809)
- CourtListener cluster: 895114
- Block: `TxLaw.Rules.CN.BillOfRightsAndProperty` (art. I § 17, `compensableHarm`)

## Facts (from the opinion)

The City closed its West Avenue landfill in 1972. Neighbours complained of gas
odours, and the City found methane pockets, built and repaired a collection
system, bought two nearby houses as monitoring posts and field-tested the air.
Benzene was found in water wells and in gas samples. The Pollocks bought a house
nearby; their daughter, born in 1994, was diagnosed with leukemia in 1998, and a
sealed well near their yard then showed methane carrying benzene. They sued for
nuisance and negligence. A jury found both, and the court of appeals affirmed
the judgment except for exemplary damages. The City is immune from a nuisance
claim unless the nuisance amounts to a taking under art. I § 17.

## What the court decided

No taking: the City did not know its operation of the landfill was damaging the
Pollocks' property, or that damage was a necessary result. Knowing that gas can
migrate from landfills is not enough, and negligence is not enough. Judgment
reversed and rendered for the City.

> "there is no evidence that the City knew that the Pollocks’ property was being damaged or that damage was a necessary consequence."

Results checked:

1. The gas migration is not a compensable taking.
2. Rejected: the nuisance judgment, affirmed below, stands as a taking.

## Formalization notes

- Governing date: the pregnancy, 1993-1994 (1 January 1994 stands in). The words
  of § 17 that decide this were the same then.
- Both knowledge fields are `false`: the opinion says the record held no evidence
  of knowledge. The court assumed the City was negligent; negligence has no
  field, which is the rule being tested.
- `forPublicUse := true` is assumed in the City's disfavour (running a municipal
  landfill), so the result turns on knowledge.
- Not modelled: the expert-evidence and causation holdings (personal injury) and
  the Tort Claims Act. Not legal advice.
