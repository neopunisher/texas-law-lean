import TxLaw.Cases.Harness
import TxLaw.Rules.CP.AppellateJurisdiction
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CP.AppellateJurisdiction

/-! The facts of `cases/tex-2002-bmc-software-v-marchand-1404975/case.md`, formalized. -/

namespace Cases.C1404975

def signed : Day := date 2000 6 1
def filed : Day := date 1998 6 1

#date "the trial court signed the order appealed" (date 2000 6 1)

def specialAppearance : Order :=
  { signed := signed, actionFiled := filed, motion := .specialAppearance, outcome := .denied }

def review : Review :=
  { orderSigned := signed, actionFiled := filed, interlocutory := true,
    under51_014a := subdivisions specialAppearance, dissent := true }

#rules specialAppearance
#rules review

#claim "The denied special appearance was appealable under § 51.014(a)(7)" :
  subdivisions { specialAppearance with signed := signed } = [7]

#claim "Without the dissent, the interlocutory appeal is conclusive in the court of appeals" :
  finalInCourtOfAppeals { review with orderSigned := signed, dissent := false } = true

#claim "The dissent below gives the Supreme Court jurisdiction" :
  supremeCourtHasJurisdiction { review with orderSigned := signed } = true

end Cases.C1404975
