import TxLaw.Cases.Harness
import TxLaw.Rules.CP.CommonClaims
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CP.CommonClaims

/-! The facts of `cases/tex-2019-baylor-v-weems-4614294/case.md`, formalized. -/

namespace Cases.C4614294

#date "the suit was filed (stand-in date)" (date 2016 1 4)

/-- A nurse's record of a patient's injury, said to be false; the hospital is sued. -/
def claim : ClaimFacts :=
  { defendant := .healthCareProvider, duringPatientCare := true,
    professionalOrAdministrativeService := true }

/-- No report was served. Filing, answer and decision dates are stand-ins. -/
def motion : ReportCase :=
  { claim := claim, filed := date 2016 1 4, answered := some (date 2016 2 1),
    decided := date 2017 6 1 }

#rules motion claim

#claim "The falsified-record claim is a health care liability claim" :
  isHealthCareLiabilityClaim claim = true

#claim "No expert report was served: dismissal with prejudice and fees" :
  dispose motion = .dismissedWithFees

#rejected "Court of appeals: a record-fabrication claim is outside § 74.351" :
  dispose motion = .notGoverned

end Cases.C4614294
