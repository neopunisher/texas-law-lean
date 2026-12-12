import TxLaw.Cases.Harness
import TxLaw.Rules.LG.ConsolidatedCourtCosts
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.LG.ConsolidatedCourtCosts

/-! The facts of `case.md`, formalized. -/

namespace Cases.C10302940

#date "judgment of conviction (Gov't Code § 51.608)" (date 2022 10 20)

/-- Aggravated sexual assault of a child, committed 8 July 2019. -/
def bradshaw : Case := { offense := .graded .first, committed := 2019_07_08 }

#rules bradshaw

#claim "The state consolidated court cost is $185" :
  stateFee bradshaw = 185_00

#rejected "Appellant: the state consolidated court cost is $133" :
  stateFee bradshaw = 133_00

end Cases.C10302940
