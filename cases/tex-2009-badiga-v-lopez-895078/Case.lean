import TxLaw.Cases.Harness
import TxLaw.Rules.CP.CommonClaims
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.CP.CommonClaims

/-! The facts of `cases/tex-2009-badiga-v-lopez-895078/case.md`, formalized. -/

namespace Cases.C895078

def filed : Day := date 2003 10 24
#date "the suit was filed" (date 2003 10 24)

/-- The second motion, decided 10 August 2004. -/
def lopez (d : Day) : ReportCase :=
  { claim := { defendant := .physician, healthExpertNeeded := true, duringPatientCare := true },
    filed := d, reports := [{ served := date 2004 6 8 }], decided := date 2004 8 10 }

#rules (lopez filed)

#claim "The expert report was due by 23 February 2004" :
  reportDeadline (lopez filed) = some (date 2004 2 23)

#claim "No report timely served: the denial is appealable although an extension was granted" :
  denialAppealable true true (!(curableReports (lopez filed)).isEmpty) = true

#rejected "Court of appeals: the appeal attacks the extension, so there is no jurisdiction" :
  denialAppealable true true (!(curableReports (lopez filed)).isEmpty) = false

end Cases.C895078
