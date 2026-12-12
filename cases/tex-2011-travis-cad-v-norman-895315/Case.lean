import TxLaw.Cases.Harness
import TxLaw.Rules.CP.AppellateJurisdiction
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CP.AppellateJurisdiction

/-! The facts of `cases/tex-2011-travis-cad-v-norman-895315/case.md`, formalized. -/

namespace Cases.C895315

#date "the trial court denied the plea (stand-in day)" (date 2007 6 1)

def signed : Day := date 2007 6 1

/-- The order denying the district's plea to the jurisdiction. -/
def pleaDenied : Order :=
  { signed := signed, actionFiled := date 2006 10 1, motion := .pleaToJurisdiction,
    movant := .specialDistrict, grounds := { agencyFirst := true }, outcome := .denied }

/-- The petition for review from the court of appeals' affirmance. -/
def review : Review :=
  { orderSigned := signed, actionFiled := date 2006 10 1, interlocutory := true,
    under51_014a := [8] }

#rules pleaDenied
#rules review

#claim "The denial of the plea was appealable under § 51.014(a)(8)" :
  appealableByRight pleaDenied = true

#claim "It falls under subdivision (8)" : subdivisions pleaDenied = [8]

#claim "Interlocutory appeal: the Supreme Court's jurisdiction is limited by § 22.225(b)(3)" :
  b3_interlocutoryFinal review = true

#claim "The Court may still decide whether the court of appeals applied its jurisdiction" :
  mayDecideAppealsCourtsJurisdiction false = true

end Cases.C895315
