import TxLaw.Cases.Harness
import TxLaw.Rules.CP.CommonClaims
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.CP.CommonClaims

/-! The facts of `cases/tex-2011-turtle-healthcare-v-linan-2829286/case.md`, formalized. -/

namespace Cases.C2829286

/-- Stand-in: the filing date is not stated (after July 2005). -/
def filed : Day := date 2005 10 1
#date "the suit was filed (stand-in; not stated)" (date 2005 10 1)

/-- One claim on all the underlying facts; no report. -/
def linan (d : Day) : ReportCase :=
  { claim := { defendant := .healthCareProvider, duringPatientCare := true },
    filed := d, reports := [], decided := addDays d 200 }

#rules (linan filed)

#claim "The claims are health care liability claims" :
  isHealthCareLiabilityClaim (linan filed).claim = true

#claim "No expert report served: the claims must be dismissed" :
  dispose (linan filed) = .dismissedWithFees

#claim "Turtle's request for fees and costs is to be considered: fees follow dismissal" :
  feesToDefendant (linan filed) = true

#rejected "Trial court: not health care liability claims, so § 74.351 does not apply" :
  dispose (linan filed) = .notGoverned

end Cases.C2829286
