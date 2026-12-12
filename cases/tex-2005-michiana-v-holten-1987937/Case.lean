import TxLaw.Cases.Harness
import TxLaw.Rules.CP.AppellateJurisdiction
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CP.AppellateJurisdiction

/-! The facts of `cases/tex-2005-michiana-v-holten-1987937/case.md`, formalized. -/

namespace Cases.C1987937

#date "the trial court denied the special appearance (stand-in day)" (date 2002 6 1)

def signed : Day := date 2002 6 1

/-- The order denying the dealer's special appearance. -/
def order (d : Day) : Order :=
  { signed := d, actionFiled := date 2001 6 1, motion := .specialAppearance,
    outcome := .denied }

/-- The petition for review, the courts of appeals being split. -/
def review (d : Day) : Review :=
  { orderSigned := d, actionFiled := date 2001 6 1, interlocutory := true,
    under51_014a := [7], conflict := some { wouldOverrule := true } }

#rules (order signed)
#rules (review signed)

#claim "The denial of the special appearance was appealable under § 51.014(a)(7)" :
  subdivisions (order signed) = [7]

#claim "The conflict gives the Supreme Court jurisdiction of the interlocutory appeal" :
  supremeCourtHasJurisdiction (review signed) = true

end Cases.C1987937
