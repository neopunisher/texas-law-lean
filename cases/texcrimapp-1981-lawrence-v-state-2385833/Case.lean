import TxLaw.Cases.Harness
import TxLaw.Rules.CR.PleasAndWaivers
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.PleasAndWaivers

/-! The facts of `cases/texcrimapp-1981-lawrence-v-state-2385833/case.md`, formalized. -/

namespace Cases.C2385833

#date "the plea was taken (stand-in)" (date 1980 1 1)
def pleaded : Day := date 1980 1 1

/-- The State's attorney never signed (so nothing signed was filed). -/
def waiver : Waiver :=
  { charge := .felony, stateSigned := false, stateFiledBeforePlea := false }

def appeal : WaiverAppeal := { waiver := waiver }

#rules waiver pleaded

#claim "The waiver did not comply with art. 1.13" : validWaiver waiver pleaded = false

#claim "Reversed on direct appeal for want of the State's signed consent" :
  waiverReversed appeal pleaded (date 1981 12 9) = true

end Cases.C2385833
