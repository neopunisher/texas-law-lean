import TxLaw.Cases.Harness
import TxLaw.Rules.CP.CommonClaims
import TxLaw.Rules.CP.AppellateJurisdiction
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-2008-leland-v-brandal-895008/case.md`, formalized. -/

namespace Cases.C895008

#date "the suit was filed (stand-in day)" (date 2003 9 15)

def filed : Day := date 2003 9 15
def signed : Day := date 2004 2 1

/-- Standard of care and breach; no causation opinion relied on. -/
def standardReport : CP.CommonClaims.Report :=
  { served := date 2003 12 1, author := .dentist, explainsCausation := false }

/-- The causation report whose author's qualification was not shown. -/
def causationReport : CP.CommonClaims.Report :=
  { served := date 2003 12 1, qualifiedOnCausation := false }

def motion (d : Day) : CP.CommonClaims.ReportCase :=
  { claim := { defendant := .healthCareProvider, duringPatientCare := true }, filed := d,
    defendantIs := .dentist, reports := [standardReport, causationReport],
    objected := some (date 2003 10 30), decided := signed }

/-- The order denying Leland's motion to dismiss. -/
def order (d : Day) : CP.AppellateJurisdiction.Order :=
  { signed := signed, actionFiled := d, motion := .healthCareDismissal, outcome := .denied,
    reportServed := !(CP.CommonClaims.curableReports (motion d)).isEmpty }

/-- The petition for review, the justices below having disagreed. -/
def review (d : Day) : CP.AppellateJurisdiction.Review :=
  { orderSigned := signed, actionFiled := d, interlocutory := true, under51_014a := [9],
    dissent := true }

#rules (motion filed)
#rules (review filed)

#claim "A deficient but timely report may get one 30-day extension" :
  CP.CommonClaims.dispose (motion filed) = .extensionAvailable

#rejected "Leland: found deficient only on appeal, the claim must be dismissed" :
  CP.CommonClaims.dispose (motion filed) = .dismissedWithFees

#claim "The denial of the motion was appealable under § 51.014(a)(9)" :
  CP.AppellateJurisdiction.subdivisions (order filed) = [9]

#claim "The dissent below gives the Supreme Court jurisdiction" :
  CP.AppellateJurisdiction.supremeCourtHasJurisdiction (review filed) = true

end Cases.C895008
