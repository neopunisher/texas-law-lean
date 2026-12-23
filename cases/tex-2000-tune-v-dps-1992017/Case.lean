import TxLaw.Cases.Harness
import TxLaw.Rules.GV.HandgunLicenseEligibility
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-2000-tune-v-dps-1992017/case.md`, formalized. -/

namespace Cases.C1992017

#date "the license application was filed" (date 1996 6 1)

/-- The 1972 felony theft. -/
def theft : GV.HandgunLicenseEligibility.Offense := { txFelonyWhenCommitted := true }

/-- The 1972 adjudication, later set aside and the indictment dismissed. -/
def conviction1972 : GV.HandgunLicenseEligibility.Conviction :=
  { offense := theft, date := date 1972 6 1, setAside := true }

/-- Tune, applying in 1996. -/
def tune : GV.HandgunLicenseEligibility.Applicant :=
  { applicationDate := date 1996 6 1, convictions := [conviction1972] }

#rules tune

#claim "The set-aside 1972 conviction still fails § 411.172(a)(3)" :
  GV.HandgunLicenseEligibility.a3 tune = false

#claim "Tune was not eligible for a license" :
  GV.HandgunLicenseEligibility.eligible tune = false

#rejected "The county court: Tune was eligible" :
  GV.HandgunLicenseEligibility.eligible tune = true

end Cases.C1992017
