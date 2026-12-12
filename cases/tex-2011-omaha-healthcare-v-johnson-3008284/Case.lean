import TxLaw.Cases.Harness
import TxLaw.Rules.CP.CommonClaims
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.CP.CommonClaims

/-! The facts of `cases/tex-2011-omaha-healthcare-v-johnson-3008284/case.md`, formalized. -/

namespace Cases.C3008284

/-- Stand-in: the filing date is not stated. -/
def filed : Day := date 2004 6 1
#date "the suit was filed (stand-in; not stated)" (date 2004 6 1)

def pestControl : SafetyFacts :=
  { protectingPatients := true, wherePatientsReceiveCare := true,
    claimantSeekingOrReceivingCare := true, requiredByAgencyOrAccreditor := true }

def reed (d : Day) : ReportCase :=
  { claim := { defendant := .healthCareProvider, duringPatientCare := true,
               safety := pestControl },
    filed := d, reports := [], decided := addDays d 200 }

#rules (reed filed)

#claim "Johnson's claim is a health care liability claim" :
  isHealthCareLiabilityClaim (reed filed).claim = true

#claim "It is one as a safety claim alone, on the recited factors" :
  isHealthCareLiabilityClaim
    { (reed filed).claim with duringPatientCare := false } = true

#claim "No expert report: the claim must be dismissed with fees" :
  dispose (reed filed) = .dismissedWithFees

#rejected "Court of appeals: not a health care liability claim" :
  dispose (reed filed) = .notGoverned

end Cases.C3008284
