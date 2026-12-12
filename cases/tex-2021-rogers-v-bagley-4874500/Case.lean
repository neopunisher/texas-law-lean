import TxLaw.Cases.Harness
import TxLaw.Rules.CP.CommonClaims
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CP.CommonClaims

/-! The facts of `cases/tex-2021-rogers-v-bagley-4874500/case.md`, formalized. -/

namespace Cases.C4874500

#date "the suit was filed (stand-in date)" (date 2016 1 4)

/-- Psychiatric nurse assistants restraining and injecting a committed patient. -/
def againstPNAs : ClaimFacts := { defendant := .healthCareProvider, duringPatientCare := true }
/-- Supervisors said to have failed to train and supervise them. -/
def againstSupervisors : ClaimFacts :=
  { defendant := .healthCareProvider, duringPatientCare := true }
/-- The treating physician said to have ignored serious medical needs. -/
def againstDoctor : ClaimFacts := { defendant := .physician, duringPatientCare := true }

/-- The motion on the claim against the Center. No report. Dates are stand-ins. -/
def motion : ReportCase :=
  { claim := { defendant := .healthCareProvider, duringPatientCare := true },
    filed := date 2016 1 4, answered := some (date 2016 2 1), decided := date 2017 6 1 }

#rules motion againstPNAs

#claim "The § 1983 excessive-force claim against the PNAs is a health care liability claim" :
  isHealthCareLiabilityClaim againstPNAs = true

#claim "The claim against the supervisors is a health care liability claim" :
  isHealthCareLiabilityClaim againstSupervisors = true

#claim "The claim against the treating physician is a health care liability claim" :
  isHealthCareLiabilityClaim againstDoctor = true

#claim "No report: the claim against the Center is dismissed with prejudice, with fees" :
  dispose motion = .dismissedWithFees

#rejected "Court of appeals: § 1983 preempts, so the motion was rightly denied" :
  dispose motion = .motionDenied

#claim "The order denying dismissal could be appealed" :
  denialAppealable true false false = true

end Cases.C4874500
