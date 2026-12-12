import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.CR.StatementsAndSuppression

/-! The facts of `cases/texcrimapp-1979-rice-v-state-1520233/case.md`, formalized. -/

namespace Cases.C1520233

#date "the offense was committed" (date 1976 3 24)

def rucker : Witness := { affirmativeAct := true, sharedIntent := true }

def other : List Item := [.withAccompliceNearOffense, .suspiciousConduct, .offenseOccurred]

#rules rucker other

#claim "Rucker's testimony needs corroboration" : corroborationRequired rucker = true

#claim "On rehearing: corroboration sufficient, conviction affirmed" :
  maySustainConviction rucker other = true

end Cases.C1520233
