import TxLaw.Cases.Harness
import TxLaw.Rules.CP.CommonClaims
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.CP.CommonClaims

/-! The facts of `cases/tex-2011-stockton-v-offenbach-895297/case.md`, formalized. -/

namespace Cases.C895297

def filed : Day := date 2007 6 13
#date "the suit was filed" (date 2007 6 13)

def stockton (d : Day) : ReportCase :=
  { claim := { defendant := .physician, healthExpertNeeded := true, duringPatientCare := true },
    filed := d, reports := [{ served := date 2008 4 9 }], decided := date 2008 7 1 }

#rules (stockton filed)

#claim "The expert report was due by 11 October 2007" :
  reportDeadline (stockton filed) = some (date 2007 10 11)

#claim "Served after the deadline: dismissal with fees, whatever the diligence" :
  dispose (stockton filed) = .dismissedWithFees

#rejected "Trial court: the 120-day deadline does not apply, motion denied" :
  dispose (stockton filed) = .motionDenied

#claim "The order denying the motion to dismiss was appealable" :
  denialAppealable true false (!(curableReports (stockton filed)).isEmpty) = true

end Cases.C895297
