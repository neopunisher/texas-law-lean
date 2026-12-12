import TxLaw.Cases.Harness
import TxLaw.Rules.CR.PleasAndWaivers
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.CR.PleasAndWaivers

/-! The facts of `cases/texcrimapp-2009-moore-v-state-2007385/case.md`. -/

namespace Cases.C2007385

#date "the plea was entered" (date 2006 1 4)
def pleaDay : Day := date 2006 1 4

def plea : PleaContext := { charge := .felony, bargain := true }

#rules plea pleaDay

#claim "The court's rejection of the bargain required it to permit withdrawal of the plea" :
  mayWithdrawPlea plea.bargain true pleaDay = true

#claim "The complaint is forfeited by failing to raise it in the trial court" :
  lostBySilence .otherStatutory = true

end Cases.C2007385
