import TxLaw.Cases.Harness
import TxLaw.Rules.CP.CommonClaims
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CP.CommonClaims

/-! The facts of `cases/tex-2023-uriegas-v-kenmar-9426740/case.md`, formalized. -/

namespace Cases.C9426740

#date "the suit was filed (stand-in date)" (date 2019 6 3)
def filed : Day := date 2019 6 3

/-- Failure to supervise and treat a resident of a care facility. -/
def claim : ClaimFacts := { defendant := .healthCareProvider, duringPatientCare := true }

/-- Nurse Hildebrandt's report: it addresses standard, breach and causation. -/
def nurseReport : Report := { served := date 2019 9 3, author := .nurse }
/-- Dr. Cascio, an orthopedic surgeon. -/
def physicianReport : Report := { served := date 2019 11 15 }

/-- The motion as it stood on the nurse's report, with a timely objection.
Dates are stand-ins. -/
def onNurseReport : ReportCase :=
  { claim := claim, filed := filed, answered := some (date 2019 7 1),
    defendantIs := .other, reports := [nurseReport], objected := some (date 2019 9 16),
    decided := date 2019 11 1 }

#rules onNurseReport claim

#rejected "A registered nurse may give the causation opinion" :
  causationAuthorOk .other filed nurseReport = true

#claim "The orthopedic surgeon may give the causation opinion" :
  causationAuthorOk .other filed physicianReport = true

#claim "On the nurse's report alone, one 30-day extension may be granted" :
  dispose onNurseReport = .extensionAvailable

end Cases.C9426740
