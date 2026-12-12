import TxLaw.Cases.Harness
import TxLaw.Rules.CP.CommonClaims
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CP.CommonClaims

/-! The facts of `cases/tex-2023-collin-creek-v-faber-9411188/case.md`, formalized. -/

namespace Cases.C9411188

#date "the suit was filed (stand-in date)" (date 2016 3 3)

/-- A resident hurt while an assistant wheeled her on her walker over a cracked walk. -/
def claim : ClaimFacts :=
  { defendant := .healthCareProvider,
    safety :=
      { protectingPatients := true, wherePatientsReceiveCare := true,
        claimantSeekingOrReceivingCare := true, professionalSafetyStandard := true,
        instrumentUsedInHealthCare := true, requiredByAgencyOrAccreditor := true } }

/-- No report was served. Dates are stand-ins. -/
def motion : ReportCase :=
  { claim := claim, filed := date 2016 3 3, answered := some (date 2016 4 1),
    decided := date 2017 6 1 }

#rules motion claim

#claim "The claim, pleaded as premises liability, is a health care liability claim" :
  isHealthCareLiabilityClaim claim = true

#claim "No expert report: dismissed with prejudice, with fees" :
  dispose motion = .dismissedWithFees

#rejected "En banc court of appeals: not a health care liability claim" :
  dispose motion = .notGoverned

end Cases.C9411188
