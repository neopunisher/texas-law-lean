import TxLaw.Cases.Harness
import TxLaw.Rules.CP.AppellateJurisdiction
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CP.AppellateJurisdiction

/-! The facts of `cases/tex-2004-state-farm-v-lopez-894619/case.md`, formalized. -/

namespace Cases.C894619

def signed : Day := date 1999 9 1
def filed : Day := date 1998 6 1

#date "the trial court signed the order appealed" (date 1999 9 1)

def certification : Order :=
  { signed := signed, actionFiled := filed, motion := .classCertification, outcome := .granted }

def review : Review :=
  { orderSigned := signed, actionFiled := filed, interlocutory := true,
    under51_014a := subdivisions certification, conflict := some { wouldOverrule := true } }

#rules certification
#rules review

#claim "The class certification order was appealable under § 51.014(a)(3)" :
  subdivisions { certification with signed := signed } = [3]

#claim "The 2003 petition-for-review route for certification orders does not apply" :
  d_petitionAllowed { review with orderSigned := signed } = false

#claim "Without a conflict the certification appeal is final in the court of appeals" :
  finalInCourtOfAppeals { review with orderSigned := signed, conflict := none } = true

#claim "The conflict with Bernal gives the Supreme Court jurisdiction" :
  supremeCourtHasJurisdiction { review with orderSigned := signed } = true

end Cases.C894619
