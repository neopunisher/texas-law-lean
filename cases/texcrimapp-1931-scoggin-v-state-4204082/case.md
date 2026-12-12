# Scoggin v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 4 February 1931 (with an opinion on rehearing)
- CourtListener cluster: 4204082
- Block: `TxLaw.Rules.CR.StatementsAndSuppression` (art. 38.23; art. 727a, C.C.P. 1925, then)

## Facts (from the opinion)

The sheriff saw appellant and two others drive through Brady at a high rate of
speed, pursued them at sixty to sixty-five miles an hour and overtook them about
five miles out of town. The car appeared heavily loaded. After appellant stopped,
the sheriff walked up to the car and smelled whisky, then told him he was under
arrest for speeding. He found a fruit jar of whisky in the car, and after taking
appellant to town searched the car and found about 55 gallons. The sheriff was
not wearing the cap and badge that chapter 47, Acts of the 41st Legislature, 2d
Called Session (1929), required of an officer arresting for speeding. He had no
warrant of arrest and no search warrant.

## What the court decided

The testimony about the search was admissible; the judgment was affirmed, and
rehearing overruled. The court held that the officer had the right to arrest for
speeding, that evidence of whisky discovered at or soon after the arrest gave a
right of search, and that the uniform requirement of chapter 47 was
unconstitutional.

> "his right of search would follow under the facts of this case"

## Formalization notes

- The opinion gives no date for the offense. The decision date stands in; any
  day before 1 September 1987 gives the same result.
- One `Evidence` item for the search of the car: `sawOrSmelledContraband` from
  the sheriff's smelling whisky.
- `brokeStatute := false` takes as given the court's holding that the uniform
  requirement of chapter 47 was void (art. I § 28 and art. II § 1). No block
  computes that: `BillOfRightsAndProperty.measureViolates` lists nine measures
  and this is not one. The claim tests only the search rule (smell of whisky
  justifies a warrantless vehicle search), not the arrest or the statute. Had the
  requirement been valid, the arrest would have broken it and the block's answer
  would turn on `brokeStatute := true`.
- The arrest for speeding was made under art. 803, P.C. 1925; art. 14.01's text
  as modelled dates from 1967 and is not used.
