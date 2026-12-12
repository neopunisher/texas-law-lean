import TxLaw.Cases.Harness
import TxLaw.Rules.CP.AppellateJurisdiction
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CP.AppellateJurisdiction

/-! The facts of `cases/tex-2002-butnaru-v-ford-1579981/case.md`, formalized. -/

namespace Cases.C1579981

def signed : Day := date 1999 12 1
def filed : Day := date 1999 11 1

#date "the trial court signed the order appealed" (date 1999 12 1)

def injunction : Order :=
  { signed := signed, actionFiled := filed, motion := .temporaryInjunction, outcome := .granted }

/-- Opposite answers to the same open-courts question. -/
def review : Review :=
  { orderSigned := signed, actionFiled := filed, interlocutory := true,
    under51_014a := subdivisions injunction, conflict := some { wouldOverrule := true } }

#rules injunction
#rules review

#claim "The temporary injunction was appealable by right under § 51.014(a)(4)" :
  subdivisions { injunction with signed := signed } = [4]

#claim "Without a conflict, the temporary injunction appeal is final in the court of appeals" :
  finalInCourtOfAppeals { review with orderSigned := signed, conflict := none } = true

#claim "The conflict with McDavid Nissan gives the Supreme Court jurisdiction" :
  supremeCourtHasJurisdiction { review with orderSigned := signed } = true

end Cases.C1579981
