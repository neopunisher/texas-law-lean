import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases

/-! The facts of the case in `case.md`, formalized. -/

namespace Cases.C4179831

open TxLaw.Rules.CR.StatementsAndSuppression

#date "the dwelling was searched (stand-in: the decision date)" (date 1927 6 22)
def obtained : Day := date 1927 6 22

/-- Search of appellant's tent home on a warrant whose affidavit stated only
that the affiants had reason to believe. -/
def homeSearch : Evidence :=
  { act := .homeSearch, warrant := some { statesFacts := false } }

#rules homeSearch obtained

#claim "The whisky found on the warrant was improperly received" :
  excludedOn obtained homeSearch = true

#rejected "Admissible on the warrant (trial court)" : excludedOn obtained homeSearch = false

end Cases.C4179831
