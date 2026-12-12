import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.CR.StatementsAndSuppression

/-! The facts of `cases/texcrimapp-1967-taylor-v-state-1526233/case.md`. -/

namespace Cases.C1526233

#date "the car was searched (before the 1967 opinion; day not given)" (date 1966 6 1)
def obtained : Day := date 1966 6 1

/-- Opening the door and bag at the magistrate's office to find the owner, the
driver being inside the office. -/
def firstEntry : Evidence :=
  { act := .vehicleSearch, specificFacts := true, seizedAsStolen := true }

/-- The trunk an hour later, after money and pistols had been seen in the car. -/
def trunk : Evidence :=
  { act := .vehicleSearch, sawOrSmelledContraband := true }

#rules obtained firstEntry

#claim "The entry into the car to find its owner was lawful" :
  excludedOn obtained firstEntry = false

#claim "The marihuana from the trunk was admissible" :
  excludedOn obtained trunk = false

end Cases.C1526233
