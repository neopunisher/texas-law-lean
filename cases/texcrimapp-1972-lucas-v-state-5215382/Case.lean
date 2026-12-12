import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.CR.StatementsAndSuppression

/-! The facts of `cases/texcrimapp-1972-lucas-v-state-5215382/case.md`, formalized. -/

namespace Cases.C5215382

#date "the offense was committed" (date 1970 9 14)

def singleton : Witness := { affirmativeAct := true, sharedIntent := true }

def other : List Item := [.fruitsOrWeapon, .associationOnly, .offenseOccurred]

#rules singleton other

#claim "Singleton's testimony needs corroboration" : corroborationRequired singleton = true

#claim "Corroboration sufficient: conviction affirmed" :
  maySustainConviction singleton other = true

end Cases.C5215382
