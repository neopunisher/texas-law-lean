import TxLaw.Cases.Harness
import TxLaw.Rules.CP.CommonClaims
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CP.CommonClaims

/-! The facts of `cases/tex-2020-coming-attractions-v-texas-health-4729395/case.md`, formalized. -/

namespace Cases.C4729395

#date "the exposure the claim rests on" (date 2014 10 1)

/-- The bridal shop's negligence claim against the hospital. -/
def claim : ClaimFacts :=
  { defendant := .healthCareProvider,
    professionalOrAdministrativeService := true,
    safety :=
      { protectingPatients := true,
        professionalSafetyStandard := true,
        instrumentUsedInHealthCare := true,
        requiredByAgencyOrAccreditor := true },
    accrued := some (date 2014 10 1) }

/-- The motion to dismiss. No expert report was served. The three dates are
stand-ins. -/
def motion : ReportCase :=
  { claim := claim, filed := date 2015 6 1, answered := some (date 2015 7 1),
    reports := [], decided := date 2016 6 1 }

#rules claim
#rules motion

#claim "The shop's allegations state a health care liability claim" :
  isHealthCareLiabilityClaim claim = true

#claim "Dismissal affirmed: no expert report was filed" :
  dispose motion = .dismissedWithFees

#rejected "Trial court: motion to dismiss denied" :
  dispose motion = .motionDenied

end Cases.C4729395
