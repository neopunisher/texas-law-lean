import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.CR.StatementsAndSuppression

/-! The facts of `cases/texcrimapp-1982-paulus-v-state-1509805/case.md`, formalized. -/

namespace Cases.C1509805

#date "the offense was committed" (date 1972 9 24)

def mckittrick : Witness := { chargedSameOrLesser := true }

def other : List Item :=
  [.associationOnly, .motiveOrOpportunity, .tiedToPreparation, .offenseOccurred]

#rules mckittrick other

#claim "McKittrick's testimony needs corroboration" : corroborationRequired mckittrick = true

#claim "On rehearing: the circumstances together corroborate her; affirmed" :
  maySustainConviction mckittrick other = true

end Cases.C1509805
