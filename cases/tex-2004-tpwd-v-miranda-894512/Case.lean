import TxLaw.Cases.Harness
import TxLaw.Rules.CP.AppellateJurisdiction
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CP.AppellateJurisdiction

/-! The facts of `cases/tex-2004-tpwd-v-miranda-894512/case.md`, formalized. -/

namespace Cases.C894512

def signed : Day := date 2000 9 1
def filed : Day := date 1999 5 7

def denial : Order :=
  { signed := signed, actionFiled := filed, motion := .pleaToJurisdiction,
    movant := .stateOrAgency, grounds := { governmentalImmunity := true },
    outcome := .denied }

def review : Review :=
  { orderSigned := signed, actionFiled := filed, interlocutory := true,
    under51_014a := [8], dissent := false, conflict := some { wouldOverrule := true } }

#date "the order denying the plea was signed" (date 2000 9 1)

#rules denial
#rules review

#claim "The denial of the Department's plea is appealable (a)(8)" :
  subdivisions { denial with signed := signed } = [8]

#claim "Conflict keeps the appeal from being final below" :
  finalInCourtOfAppeals { review with orderSigned := signed } = false

#claim "The Supreme Court has jurisdiction for conflict" :
  supremeCourtHasJurisdiction { review with orderSigned := signed } = true

end Cases.C894512
