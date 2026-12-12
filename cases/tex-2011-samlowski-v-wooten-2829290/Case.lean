import TxLaw.Cases.Harness
import TxLaw.Rules.CP.CommonClaims
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.CP.CommonClaims

/-! The facts of `cases/tex-2011-samlowski-v-wooten-2829290/case.md`, formalized. -/

namespace Cases.C2829290

/-- Stand-in: the filing date is not stated. -/
def filed : Day := date 2005 1 3
#date "the suit was filed (stand-in; not stated)" (date 2005 1 3)

/-- Dr. Patman's report, served 105 days after suit, deficient on causation. -/
def patman (d : Day) : Report := { served := addDays d 105, explainsCausation := false }

def wooten (d : Day) : ReportCase :=
  { claim := { defendant := .physician, healthExpertNeeded := true, duringPatientCare := true },
    filed := d, reports := [patman d], objected := some (addDays d 115),
    decided := addDays d 200 }

#rules (wooten filed)

#claim "The deficient report was timely served" :
  curableReports (wooten filed) = [patman filed]

#claim "A timely but deficient report: the court may grant one 30-day extension or dismiss" :
  dispose (wooten filed) = .extensionAvailable

end Cases.C2829290
