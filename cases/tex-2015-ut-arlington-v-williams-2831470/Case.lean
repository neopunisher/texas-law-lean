import TxLaw.Cases.Harness
import TxLaw.Rules.CP.AppellateJurisdiction
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CP.AppellateJurisdiction

/-! The facts of `cases/tex-2015-ut-arlington-v-williams-2831470/case.md`, formalized. -/

namespace Cases.C2831470

def signed : Day := date 2012 6 1
def filed : Day := date 2011 6 1

#date "the trial court signed the order appealed" (date 2012 6 1)

def plea : Order :=
  { signed := signed, actionFiled := filed, motion := .pleaToJurisdiction,
    movant := .publicUniversity, grounds := { governmentalImmunity := true },
    outcome := .denied }

def review : Review :=
  { orderSigned := signed, actionFiled := filed, interlocutory := true,
    under51_014a := subdivisions plea, conflict := some { inconsistent := true } }

#rules plea
#rules review

#claim "UTA's denied plea was appealable to the court of appeals under § 51.014(a)(8)" :
  subdivisions { plea with signed := signed } = [8]

#rejected "UTA: § 51.014(a)(8) itself gives the Supreme Court jurisdiction" :
  supremeCourtHasJurisdiction { review with orderSigned := signed, conflict := none } = true

#claim "The conflict gives the Supreme Court jurisdiction" :
  supremeCourtHasJurisdiction { review with orderSigned := signed } = true

end Cases.C2831470
