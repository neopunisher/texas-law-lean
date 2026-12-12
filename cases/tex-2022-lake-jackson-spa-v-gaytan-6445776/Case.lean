import TxLaw.Cases.Harness
import TxLaw.Rules.CP.CommonClaims
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CP.CommonClaims

/-! The facts of `cases/tex-2022-lake-jackson-spa-v-gaytan-6445776/case.md`, formalized. -/

namespace Cases.C6445776

#date "the suit was filed (stand-in date)" (date 2017 1 4)

/-- Against Dr. Yarish: treatment of his patient, given by his spa's employee. -/
def againstYarish : ClaimFacts := { defendant := .physician, duringPatientCare := true }
/-- Against the spa and the aesthetician. -/
def againstSpa : ClaimFacts := { defendant := .healthCareProvider, duringPatientCare := true }
/-- The expert-testimony ground alone. -/
def onExpertGround : ClaimFacts :=
  { defendant := .healthCareProvider, healthExpertNeeded := true }

/-- No report was served. Dates are stand-ins. -/
def motion : ReportCase :=
  { claim := againstSpa, filed := date 2017 1 4, answered := some (date 2017 2 1),
    decided := date 2018 6 1 }

#rules motion againstYarish

#claim "The claim against the physician is a health care liability claim" :
  isHealthCareLiabilityClaim againstYarish = true

#claim "The claims against the spa and the aesthetician are health care liability claims" :
  isHealthCareLiabilityClaim againstSpa = true

#claim "The need for expert testimony is by itself enough" :
  isHealthCareLiabilityClaim onExpertGround = true

#claim "No expert report: the claims are dismissed, with fees" :
  dispose motion = .dismissedWithFees

#rejected "Court of appeals: the motion was rightly denied" :
  dispose motion = .motionDenied

#claim "The order denying dismissal could be appealed" :
  denialAppealable true false false = true

end Cases.C6445776
