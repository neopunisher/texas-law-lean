import TxLaw.Cases.Harness
import TxLaw.Rules.CP.AppellateJurisdiction
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CP.AppellateJurisdiction

/-! The facts of `cases/tex-1998-coastal-v-garza-2416739/case.md`, formalized. -/

namespace Cases.C2416739

def signed : Day := date 1996 6 1

def certification : Order :=
  { signed := signed, actionFiled := date 1995 1 1, motion := .classCertification,
    outcome := .granted }

def review : Review :=
  { orderSigned := signed, actionFiled := date 1995 1 1, interlocutory := true,
    under51_014a := [3], conflict := some {} }

#date "the class-certification order was signed" (date 1996 6 1)

#rules certification
#rules review

#claim "The certification order is appealable to the court of appeals (a)(3)" :
  subdivisions { certification with signed := signed } = [3]

#claim "The judgment on it is final in the court of appeals" :
  finalInCourtOfAppeals { review with orderSigned := signed } = true

#claim "No Supreme Court jurisdiction without a conflict" :
  supremeCourtHasJurisdiction { review with orderSigned := signed } = false

end Cases.C2416739
