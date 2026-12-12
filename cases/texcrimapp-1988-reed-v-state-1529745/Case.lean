import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.CR.StatementsAndSuppression

/-! The facts of `cases/texcrimapp-1988-reed-v-state-1529745/case.md`, formalized. -/

namespace Cases.C1529745

#date "the offense was committed" (date 1978 5 20)

def hill : Witness := { chargedSameOrLesser := true }

def other : List Item :=
  [.presentNearScene, .suspiciousConduct, .motiveOrOpportunity, .offenseOccurred]

#rules hill other

#claim "Hill's testimony needs corroboration" : corroborationRequired hill = true

#claim "The non-accomplice evidence corroborates Hill; affirmed" :
  maySustainConviction hill other = true

end Cases.C1529745
