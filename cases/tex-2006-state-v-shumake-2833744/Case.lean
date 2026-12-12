import TxLaw.Cases.Harness
import TxLaw.Rules.CP.AppellateJurisdiction
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CP.AppellateJurisdiction

/-! The facts of `cases/tex-2006-state-v-shumake-2833744/case.md`, formalized. -/

namespace Cases.C2833744

def signed : Day := date 2003 6 1

def denial : Order :=
  { signed := signed, actionFiled := date 2002 1 1, motion := .pleaToJurisdiction,
    movant := .stateOrAgency, grounds := { governmentalImmunity := true },
    outcome := .denied }

def review : Review :=
  { orderSigned := signed, actionFiled := date 2002 1 1, interlocutory := true,
    under51_014a := [8], conflict := some { wouldOverrule := true } }

#date "the order denying the plea was signed" (date 2003 6 1)

#rules denial
#rules review

#claim "The Department's interlocutory appeal lies (a)(8)" :
  subdivisions { denial with signed := signed } = [8]

#claim "Supreme Court jurisdiction for conflict" :
  supremeCourtHasJurisdiction { review with orderSigned := signed } = true

end Cases.C2833744
