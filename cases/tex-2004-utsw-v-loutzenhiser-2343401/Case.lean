import TxLaw.Cases.Harness
import TxLaw.Rules.CP.AppellateJurisdiction
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CP.AppellateJurisdiction

/-! The facts of `cases/tex-2004-utsw-v-loutzenhiser-2343401/case.md`, formalized. -/

namespace Cases.C2343401

def ruled : Day := date 2004 7 9
def signed : Day := date 2002 1 15
def filed : Day := date 1994 12 15

def notice : Requirement := { inStatute := true, required := true, dueBeforeSuit := true }

def onNotice : Order :=
  { signed := signed, actionFiled := filed, motion := .pleaToJurisdiction,
    movant := .publicUniversity, grounds := { missed := some notice }, outcome := .denied }

def onUseOfProperty : Order := { onNotice with grounds := { governmentalImmunity := true } }

def review : Review :=
  { orderSigned := signed, actionFiled := filed, interlocutory := true,
    under51_014a := [8], conflict := some { wouldOverrule := true } }

#date "the Supreme Court ruled" (date 2004 7 9)

#rules onNotice ruled
#rules review

#claim "Missed Tort Claims Act notice is not jurisdictional" :
  jurisdictional notice true ruled = false

#rejected "Medical Center: the notice requirement is jurisdictional" :
  jurisdictional notice true ruled = true

#date "the trial court refused to dismiss" (date 2002 1 15)

#claim "No interlocutory appeal of the refusal to dismiss for want of notice" :
  appealableByRight { onNotice with signed := signed } = false

#claim "The refusal to dismiss on the use-of-property ground is appealable (a)(8)" :
  subdivisions { onUseOfProperty with signed := signed } = [8]

#claim "Supreme Court jurisdiction over the interlocutory appeal, for conflict" :
  supremeCourtHasJurisdiction { review with orderSigned := signed } = true

end Cases.C2343401
