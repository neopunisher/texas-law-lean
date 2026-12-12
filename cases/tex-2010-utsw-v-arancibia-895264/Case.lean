import TxLaw.Cases.Harness
import TxLaw.Rules.CP.AppellateJurisdiction
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.CP.AppellateJurisdiction

/-! The facts of `cases/tex-2010-utsw-v-arancibia-895264/case.md`, formalized. -/

namespace Cases.C895264

#date "the Supreme Court ruled" (date 2010 10 22)

/-- Tort Claims Act § 101.101 notice. -/
def notice : Requirement := { inStatute := true, required := true, dueBeforeSuit := true }

def signedOn : Day := date 2006 6 1

def order : Order :=
  { signed := date 2006 6 1, actionFiled := date 2005 1 1, motion := .pleaToJurisdiction,
    movant := .publicUniversity, grounds := { missed := some notice }, outcome := .denied }

#rules notice
#rules order

#claim "The 2005 amendment makes notice jurisdictional in this pending suit" :
  jurisdictional notice true (date 2010 10 22) = true

#claim "The denial of Southwestern's plea was appealable under § 51.014(a)(8)" :
  subdivisions { order with signed := signedOn } = [8]

#rejected "Old law still governs the pending suit: no interlocutory appeal" :
  appealableByRight { order with signed := signedOn } = false

end Cases.C895264
