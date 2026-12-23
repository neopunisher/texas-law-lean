import TxLaw.Cases.Harness
import TxLaw.Rules.GV.HandgunLicenseEligibility
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-2000-dps-v-mclendon-1576016/case.md`, formalized. -/

namespace Cases.C1576016

#date "the license application was filed" (date 1996 6 1)

/-- The 1969 felony. -/
def offense1969 : GV.HandgunLicenseEligibility.Offense := { txFelonyWhenCommitted := true }

/-- The 1969 adjudication, vacated in 1974 by a new trial and dismissal. -/
def conviction1969 : GV.HandgunLicenseEligibility.Conviction :=
  { offense := offense1969, date := date 1969 6 1, setAside := true }

/-- McLendon, applying in 1996. -/
def mclendon : GV.HandgunLicenseEligibility.Applicant :=
  { applicationDate := date 1996 6 1, convictions := [conviction1969] }

#rules mclendon

#claim "The vacated 1969 conviction still fails § 411.172(a)(3)" :
  GV.HandgunLicenseEligibility.a3 mclendon = false

#claim "McLendon was not eligible for a license" :
  GV.HandgunLicenseEligibility.eligible mclendon = false

#rejected "The court of appeals: McLendon was eligible" :
  GV.HandgunLicenseEligibility.eligible mclendon = true

end Cases.C1576016
