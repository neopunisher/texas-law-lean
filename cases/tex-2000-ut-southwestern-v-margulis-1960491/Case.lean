import TxLaw.Cases.Harness
import TxLaw.Rules.CP.AppellateJurisdiction
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CP.AppellateJurisdiction

/-! The facts of `cases/tex-2000-ut-southwestern-v-margulis-1960491/case.md`,
formalized. -/

namespace Cases.C1960491

#date "the trial court denied summary judgment (stand-in day)" (date 1998 6 1)

def signed : Day := date 1998 6 1

/-- The order denying the two officials' motion on qualified immunity. -/
def order (d : Day) : Order :=
  { signed := d, actionFiled := date 1996 6 1, motion := .summaryJudgment,
    movant := .publicServant, grounds := { individualImmunity := true },
    outcome := .denied }

/-- The petition for review: an interlocutory appeal with no dissent or
conflict. -/
def review (d : Day) : Review :=
  { orderSigned := d, actionFiled := date 1996 6 1, interlocutory := true,
    under51_014a := [5] }

#rules (order signed)
#rules (review signed)

#claim "The denial was appealable under § 51.014(a)(5)" :
  subdivisions (order signed) = [5]

#rejected "Court of appeals: the order was not appealable" :
  appealableByRight (order signed) = false

#claim "The court of appeals' judgment on this interlocutory appeal was otherwise final" :
  finalInCourtOfAppeals (review signed) = true

#claim "The Supreme Court may still decide the court of appeals' jurisdiction" :
  mayDecideAppealsCourtsJurisdiction (review signed).criminalLawMatter = true

end Cases.C1960491
