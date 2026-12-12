import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases

/-! The facts of the case in `case.md`, formalized. -/

namespace Cases.C1779148

open TxLaw.Rules.CR.StatementsAndSuppression

#date "the residence was searched" (date 1952 8 29)
def obtained : Day := date 1952 8 29

/-- The warrant search of appellant's residence: the affidavit recited the
robbery and nothing about the house. -/
def homeSearch : Evidence :=
  { act := .homeSearch, warrant := some { statesFacts := true, linksToTarget := false } }

#rules homeSearch obtained

#claim "The rolls of nickels found on the warrant should not have been received" :
  excludedOn obtained homeSearch = true

#rejected "Admissible on the warrant (trial court and dissent)" :
  excludedOn obtained homeSearch = false

end Cases.C1779148
