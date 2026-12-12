import TxLaw.Cases.Harness
import TxLaw.Rules.CP.AppellateJurisdiction
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CP.AppellateJurisdiction

/-! The facts of `cases/tex-2004-compaq-v-lapray-894521/case.md`, formalized. -/

namespace Cases.C894521

def signed : Day := date 2001 6 1

def certification : Order :=
  { signed := signed, actionFiled := date 2000 1 1, motion := .classCertification,
    outcome := .granted }

def review : Review :=
  { orderSigned := signed, actionFiled := date 2000 1 1, interlocutory := true,
    under51_014a := [3], conflict := some { wouldOverrule := true } }

#date "the class-certification order was signed" (date 2001 6 1)

#rules certification
#rules review

#claim "The certification order is appealable to the court of appeals (a)(3)" :
  subdivisions { certification with signed := signed } = [3]

#claim "The Supreme Court has jurisdiction for conflict with Bernal" :
  supremeCourtHasJurisdiction { review with orderSigned := signed } = true

end Cases.C894521
