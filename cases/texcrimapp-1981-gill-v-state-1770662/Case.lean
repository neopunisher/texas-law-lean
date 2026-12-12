import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.StatementsAndSuppression

/-! The facts of `cases/texcrimapp-1981-gill-v-state-1770662/case.md`, formalized. -/

namespace Cases.C1770662

-- The opinion gives no date for the search; the panel opinion's date is the latest it can be.
#date "the search (latest possible day; not stated)" (date 1980 5 28)
def searched : Day := date 1980 5 28

/-- The locked trunk, opened by removing the back seat, after a marihuana
cigarette and a syringe were taken from the passenger compartment. -/
def trunkSearch : Evidence := { act := .vehicleSearch, sawOrSmelledContraband := true, lockedTrunk := true }

#rules trunkSearch searched

#claim "The tablets found in the trunk were excluded by art. 38.23" :
  excludedOn searched trunkSearch = true

end Cases.C1770662
