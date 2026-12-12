import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.CR.StatementsAndSuppression

/-! The facts of `cases/texcrimapp-1979-hernandez-v-state-1783921/case.md`, formalized. -/

namespace Cases.C1783921

#date "the offense was committed" (date 1975 9 16)

def palmira : Witness := { affirmativeAct := true, sharedIntent := true }

def other : List Item := [.offenseOccurred]

#rules palmira other

#claim "Palmira's testimony needs corroboration" : corroborationRequired palmira = true

#claim "Conviction cannot stand: she is not corroborated" :
  maySustainConviction palmira other = false

end Cases.C1783921
