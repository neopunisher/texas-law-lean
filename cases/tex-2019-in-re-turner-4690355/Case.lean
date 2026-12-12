import TxLaw.Cases.Harness
import TxLaw.Rules.CP.CommonClaims
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CP.CommonClaims

/-! The facts of `cases/tex-2019-in-re-turner-4690355/case.md`, formalized. -/

namespace Cases.C4690355

#date "the suit was pending (the Hospital's answer)" (date 2016 9 28)

/-- The claim against the Hospital: a report was served on 29 September 2016. -/
def reportOnHospital : Bool := true
/-- The potential claim against Dr. Sandate: no report was served on him. -/
def reportOnSandate : Bool := false

/-- The potential claim against Dr. Sandate, Turner's obstetrician at the delivery. -/
def againstSandate : ClaimFacts := { defendant := .physician, duringPatientCare := true }

#rules againstSandate

#claim "The potential claim against Sandate is a health care liability claim" :
  isHealthCareLiabilityClaim againstSandate = true

#claim "Claim against the Hospital: Sandate may be orally deposed" :
  discoveryAllowed .oralDeposition reportOnHospital true = true

#claim "Potential claim against Sandate: his oral deposition is stayed" :
  discoveryAllowed .oralDeposition reportOnSandate true true = false

#claim "Potential claim against Sandate: the nonparty exception (s)(3) does not reach him" :
  discoveryAllowed .nonpartyDiscovery205 reportOnSandate true true = false

end Cases.C4690355
