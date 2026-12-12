import TxLaw.Cases.Harness
import TxLaw.Rules.CP.AppellateJurisdiction
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CP.AppellateJurisdiction

/-! The facts of `cases/texapp-2016-chambers-liberty-v-state-4397720/case.md`, formalized. -/

namespace Cases.C4397720

#date "the district court denied the motions (stand-in day)" (date 2015 11 1)

/-- The order denying the District's plea to the jurisdiction. -/
def plea : Order :=
  { signed := date 2015 11 1, actionFiled := date 2015 8 1, motion := .pleaToJurisdiction,
    movant := .specialDistrict, grounds := { governmentalImmunity := true },
    outcome := .denied }

/-- The denial of the Rule 91a motion, on the same grounds. -/
def rule91a : Order := { plea with motion := .dismissal }

/-- The Commissioners' motion, sued in their official capacities. -/
def commissioners : Order := { rule91a with movant := .officialCapacity }

#rules plea

#claim "The denial of the District's plea to the jurisdiction was appealable" :
  appealableByRight plea = true

#claim "The denial of the Rule 91a motion may be heard in the interlocutory appeal" :
  appealableByRight rule91a = true

#claim "Likewise the Commissioners', sued in their official capacities" :
  appealableByRight commissioners = true

end Cases.C4397720
