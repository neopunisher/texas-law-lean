import TxLaw.Cases.Harness
import TxLaw.Rules.CP.AppellateJurisdiction
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-2011-franka-v-velasquez-895288/case.md`, formalized. -/

namespace Cases.C895288

open TxLaw.Rules.CP.AppellateJurisdiction

def signed : Day := date 2005 6 1
def filed : Day := date 2004 1 2

#date "the trial court denied the motions (placeholder day)" (date 2005 6 1)

/-- A doctor's denied summary judgment motion under § 101.106(f). -/
def motionDenied (d : Day) : Order :=
  { signed := d, actionFiled := filed, motion := .summaryJudgment,
    movant := .publicServant, grounds := { individualImmunity := true },
    outcome := .denied }

def review (d : Day) : Review :=
  { orderSigned := d, actionFiled := filed, interlocutory := true, under51_014a := [5],
    conflict := some { inconsistent := true } }

#rules (motionDenied signed)
#rules (review signed)

#claim "The denial was appealable as a denied immunity motion, § 51.014(a)(5)" :
  subdivisions (motionDenied signed) = [5]

#claim "Conflicts jurisdiction over the interlocutory appeal" :
  supremeCourtHasJurisdiction (review signed) = true

#claim "Only by way of the conflict: without it the judgment was final below" :
  finalInCourtOfAppeals { review signed with conflict := none } = true

end Cases.C895288
