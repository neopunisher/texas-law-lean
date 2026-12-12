import TxLaw.Cases.Harness
import TxLaw.Rules.CP.AppellateJurisdiction
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CP.AppellateJurisdiction

/-! The facts of `cases/tex-1995-gonzalez-v-avalos-1742448/case.md`, formalized. -/

namespace Cases.C1742448

def signed : Day := date 1994 6 1

def denial : Order :=
  { signed := signed, actionFiled := date 1993 1 1, motion := .summaryJudgment,
    movant := .publicServant, grounds := { individualImmunity := true },
    outcome := .denied }

def review : Review :=
  { orderSigned := signed, actionFiled := date 1993 1 1, interlocutory := true,
    under51_014a := [5], dissent := false, conflict := some {},
    statuteConstruction := true, importantError := true }

#date "the order denying partial summary judgment was signed" (date 1994 6 1)

#rules denial
#rules review

#claim "The denial of official immunity is appealable to the court of appeals (former (a)(5))" :
  subdivisions { denial with signed := signed } = [5]

#claim "The court of appeals' judgment is final" :
  finalInCourtOfAppeals { review with orderSigned := signed } = true

#claim "No Supreme Court jurisdiction" :
  supremeCourtHasJurisdiction { review with orderSigned := signed } = false

#rejected "Applicant: construction of a statute (or an important error of law) gives jurisdiction" :
  supremeCourtHasJurisdiction { review with orderSigned := signed, conflict := none } = true

end Cases.C1742448
