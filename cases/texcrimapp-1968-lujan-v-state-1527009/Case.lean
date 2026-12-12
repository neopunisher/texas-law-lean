import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.CR.StatementsAndSuppression

/-! The facts of `cases/texcrimapp-1968-lujan-v-state-1527009/case.md`. -/

namespace Cases.C1527009

#date "the lineup was held" (date 1967 8 25)
def obtained : Day := date 1967 8 25

/-- In-court identification resting in part on a lineup held during an arrest
assumed to be illegal. -/
def inCourtId : Evidence := { act := .arrest, inCourtIdentification := true }

#rules obtained inCourtId

#claim "In-court identification admissible despite an (assumed) illegal arrest" :
  excludedOn obtained inCourtId = false

end Cases.C1527009
