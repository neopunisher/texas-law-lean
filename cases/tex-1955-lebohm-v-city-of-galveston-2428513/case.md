# Lebohm v. City of Galveston

- Court: Supreme Court of Texas
- Docket: A-4814
- Decided: 19 January 1955; rehearing denied 2 March 1955 (275 S.W.2d 951)
- CourtListener cluster: 2428513
- Block: `TxLaw.Rules.CN.BillOfRightsAndProperty`

## Facts (from the opinion)

Mrs. Lebohm tripped on an obstruction in a Galveston street and was injured.
Section 47 of the city's charter (a special act of 1903) said the city "shall
not be liable in damages" for injuries from any defect of a street or sidewalk.
A jury found the city negligent. The trial court gave judgment for her; the
Court of Civil Appeals held Section 47 valid and an absolute defense.
Maintaining the street was a proprietary function, so the city was liable for
negligence in it at common law. The charter offered no other remedy and did not
redefine the city's duty of care.

## What the court decided

Reversed, trial court affirmed: Section 47 violates art. I § 13.

> "The charter provision is declared to be invalid."

On rehearing the court said such a law is sustained only when it reasonably
substitutes another remedy or is a reasonable exercise of the police power; no
police-power justification was advanced, and it could think of none.

Results checked:

1. Abolishing the common-law street-injury claim with no substitute violates § 13.
2. Rejected (Court of Civil Appeals): the provision is a valid, absolute defense.

## Formalization notes

- Art. I § 13 has not changed since 1876; the words applied are today's.
- Date: the injury date is not given, so `#date` is the decision date.
- `source := .commonLaw`: the court's premise that the claim was "well
  established and well defined in the common law" (a proprietary function).
- `abolishes := true`: the charter withdraws all liability. `substituteRemedy
  := false`: it "does not modify the remedy", it withdraws it.
- Not relied on by the court, so not claimed: the § 17 objection (damage to
  property), the conflict with the wrongful-death statute, and intentional
  injuries.
- The holding is limited to proprietary functions; for a governmental function
  the city was already immune.

## Analysis

Both claims hold. One gap in the block, not tested by this result: Lebohm says
withdrawal of a common-law remedy is also sustained "when it is a reasonable
exercise of the police power in the interest of the general welfare", and that
only arbitrary or unreasonable action fails. `abrogationViolates` has no input
for that and answers `some true` for every abolition without a substitute. A
law abolishing a claim for a sufficient police-power reason would get the wrong
answer; `none` (the court weighs) or a justification field would fit the
opinion. Not legal advice.
