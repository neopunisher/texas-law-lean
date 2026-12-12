import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.CR.StatementsAndSuppression

/-! The facts of `cases/texcrimapp-1972-colunga-v-state-1797973/case.md`, formalized. -/

namespace Cases.C1797973

#date "the offense was committed (stand-in; date not stated)" (date 1970 1 1)

def montez : Witness := { affirmativeAct := true, sharedIntent := true }

def other : List Item := [.anotherAccomplice, .offenseOccurred, .associationOnly]

#rules montez other

#claim "Montez's testimony needs corroboration" : corroborationRequired montez = true

#claim "Conviction cannot stand: the accomplices are not corroborated" :
  maySustainConviction montez other = false

end Cases.C1797973
