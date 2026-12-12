import TxLaw.Cases.Harness
import TxLaw.Rules.CP.AppellateJurisdiction
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-2008-dart-v-atu-local-1338-895075/case.md`, formalized. -/

namespace Cases.C895075

open TxLaw.Rules.CP.AppellateJurisdiction

def signed : Day := date 2004 6 1
def filed : Day := date 2004 3 1

#date "the trial court denied the plea (placeholder day)" (date 2004 6 1)

def pleaDenied (d : Day) : Order :=
  { signed := d, actionFiled := filed, motion := .pleaToJurisdiction,
    movant := .specialDistrict, grounds := { governmentalImmunity := true },
    outcome := .denied }

/-- Interlocutory appeal, no dissent, no conflict with a Texas decision. -/
def review (d : Day) : Review :=
  { orderSigned := d, actionFiled := filed, interlocutory := true, under51_014a := [8] }

#rules (pleaDenied signed)
#rules (review signed)

#claim "DART's denied plea was appealable under § 51.014(a)(8)" :
  subdivisions (pleaDenied signed) = [8]

#disputed "The Supreme Court had jurisdiction over the interlocutory appeal"
  "It rests on the constitutional power to resolve a conflict with the United States Supreme Court, not on §§ 22.001 or 22.225" :
  supremeCourtHasJurisdiction (review signed) = true

end Cases.C895075
