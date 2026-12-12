import TxLaw.Cases.Harness
import TxLaw.Rules.CP.CommonClaims
import TxLaw.Rules.CP.AppellateJurisdiction
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-2007-ogletree-v-matthews-2833930/case.md`, formalized. -/

namespace Cases.C2833930

#date "the suit was filed (stand-in day)" (date 2004 1 5)

def filed : Day := date 2004 1 5
def signed : Day := date 2004 8 1

/-- The radiologist's report, directed to Dr. Ogletree's care. -/
def radiologist : CP.CommonClaims.Report := { served := date 2004 3 1 }

/-- The nurses' reports, which the hospital's motion attacked. -/
def nurses : CP.CommonClaims.Report :=
  { served := date 2004 3 1, author := .nurse, qualifiedOnCausation := false }

def ogletree (d : Day) : CP.CommonClaims.ReportCase :=
  { claim := { defendant := .physician, duringPatientCare := true }, filed := d,
    reports := [radiologist], objected := some (date 2004 3 10), decided := signed }

def hospital (d : Day) : CP.CommonClaims.ReportCase :=
  { claim := { defendant := .healthCareProvider, duringPatientCare := true }, filed := d,
    defendantIs := .other, reports := [nurses], objected := some (date 2004 6 1),
    decided := signed }

/-- Denial of Ogletree's motion, with a 30-day extension. -/
def ogletreeOrder (d : Day) : CP.AppellateJurisdiction.Order :=
  { signed := signed, actionFiled := d, motion := .healthCareDismissal, outcome := .denied,
    reportServed := !(CP.CommonClaims.curableReports (ogletree d)).isEmpty,
    extensionGranted := true }

/-- Denial of the hospital's motion. -/
def hospitalOrder (d : Day) : CP.AppellateJurisdiction.Order :=
  { signed := signed, actionFiled := d, motion := .healthCareDismissal, outcome := .denied,
    reportServed := !(CP.CommonClaims.curableReports (hospital d)).isEmpty }

#rules (hospital filed)
#rules (ogletreeOrder filed)

#claim "Ogletree could not appeal the denial coupled with the extension" :
  CP.AppellateJurisdiction.appealableByRight (ogletreeOrder filed) = false

#claim "The hospital waived its objections" :
  CP.CommonClaims.objectionsWaived (hospital filed) = true

#claim "The hospital's motion to dismiss was correctly denied" :
  CP.CommonClaims.dispose (hospital filed) = .motionDenied

#rejected "Hospital: with no physician causation opinion the claim had to be dismissed" :
  CP.CommonClaims.dispose (hospital filed) = .dismissedWithFees

#claim "The denial of the hospital's motion was appealable under § 51.014(a)(9)" :
  CP.AppellateJurisdiction.subdivisions (hospitalOrder filed) = [9]

end Cases.C2833930
