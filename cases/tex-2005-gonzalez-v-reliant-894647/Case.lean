import TxLaw.Cases.Harness
import TxLaw.Rules.CP.AppellateJurisdiction
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CP.AppellateJurisdiction

/-! The facts of `cases/tex-2005-gonzalez-v-reliant-894647/case.md`, formalized. -/

namespace Cases.C894647

def refusedOn : Day := date 2002 6 1
def grantedOn : Day := date 2003 1 15
def filed : Day := date 2002 1 1

def refusal : Order :=
  { signed := refusedOn, actionFiled := filed, motion := .temporaryInjunction,
    outcome := .denied }

def grant : Order := { refusal with signed := grantedOn, outcome := .granted }

def review : Review :=
  { orderSigned := refusedOn, actionFiled := filed, interlocutory := true,
    under51_014a := [4], dissent := true, conflict := some { wouldOverrule := true } }

#date "the anti-suit injunction was refused" (date 2002 6 1)

#rules refusal
#rules review

#claim "Reliant's appeal from the refusal lies, (a)(4)" :
  subdivisions { refusal with signed := refusedOn } = [4]

#claim "Gonzalez's appeal from the grant lies, (a)(4)" :
  subdivisions { grant with signed := grantedOn } = [4]

#claim "Jurisdiction from the dissents alone" :
  supremeCourtHasJurisdiction { review with orderSigned := refusedOn, conflict := none } = true

#claim "Jurisdiction from the conflict alone" :
  supremeCourtHasJurisdiction { review with orderSigned := refusedOn, dissent := false } = true

end Cases.C894647
