import TxLaw.Cases.Harness
import TxLaw.Rules.CP.AppellateJurisdiction
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-2001-tnrcc-v-white-1560524/case.md`, formalized. -/

namespace Cases.C1560524

open TxLaw.Rules.CP.AppellateJurisdiction

def filed : Day := date 1998 6 1
def signed : Day := date 1999 6 1

#date "the trial court denied the motion (placeholder day)" (date 1999 6 1)

def pleaDenied (d : Day) : Order :=
  { signed := d, actionFiled := filed, motion := .pleaToJurisdiction, movant := .stateOrAgency,
    grounds := { governmentalImmunity := true }, outcome := .denied }

def review (d : Day) : Review :=
  { orderSigned := d, actionFiled := filed, interlocutory := true, under51_014a := [8],
    conflict := some { wouldOverrule := true } }

#rules (pleaDenied signed)
#rules (review signed)

#claim "The denial was appealable under § 51.014(a)(8)" :
  subdivisions (pleaDenied signed) = [8]

#claim "Conflicts jurisdiction over the interlocutory appeal" :
  supremeCourtHasJurisdiction (review signed) = true

#claim "Only by the conflict: otherwise the judgment was final" :
  finalInCourtOfAppeals { review signed with conflict := none } = true

end Cases.C1560524
