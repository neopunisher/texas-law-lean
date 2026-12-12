import TxLaw.Cases.Harness
import TxLaw.Rules.CP.AppellateJurisdiction
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CP.AppellateJurisdiction

/-! The facts of `cases/tex-2011-ltts-charter-v-c2-2540054/case.md`, formalized. -/

namespace Cases.C2540054

#date "the trial court denied the plea (stand-in day)" (date 2008 6 1)

def signed : Day := date 2008 6 1

/-- The order denying the charter school's plea to the jurisdiction. -/
def order (d : Day) : Order :=
  { signed := d, actionFiled := date 2007 6 1, motion := .pleaToJurisdiction,
    movant := .openEnrollmentCharterSchool, grounds := { governmentalImmunity := true },
    outcome := .denied }

#rules (order signed)

#claim "The denial of the plea was appealable under § 51.014(a)(8)" :
  subdivisions (order signed) = [8]

#rejected "Court of appeals: a charter school is no governmental unit, so no appeal lies" :
  appealableByRight (order signed) = false

end Cases.C2540054
