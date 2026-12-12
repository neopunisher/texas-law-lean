import TxLaw.Cases.Harness
import TxLaw.Precedent.ExpertReport
import TxLaw.Rules.CP.AppellateJurisdiction

open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CP.CommonClaims
open TxLaw.Rules.CP.AppellateJurisdiction
open TxLaw.Precedent.ExpertReport

/-! The facts of `cases/tex-2026-cantu-v-benavides/case.md`, formalized. -/

namespace Cases.Tex2026CantuVBenavides

def node : TxLaw.Authority.Node :=
  { key := "tex-2026-cantu-v-benavides", kind := .decision
    cite := "Cantu v. Benavides, No. 25-1028 (Tex. Dec. 4, 2026) (per curiam)"
    supplies := "A report that identifies the defendant as the surgeon and states the surgical standard of care implicates him though its breach paragraph names only the hospital; any shortfall is a curable deficiency, not an absent report, and the order granting a cure extension is not appealable."
    source := "data/raw/scotx/2026-12-04/txt/251028.txt"
    words := "We hold that the report qualifies for an extension and, because of that, the court of appeals had no jurisdiction to review the trial court’s order."
    restsOn := ["CP-74.351", "346_SW3d_546", "262_SW3d_316", "379_SW3d_248", "543_SW3d_689"]
    alsoRelies := ["Tex. Civ. Prac. & Rem. Code § 51.014(a)(9)",
      "Badiga v. Lopez, 274 S.W.3d 681 (Tex. 2009)",
      "Bush v. Columbia Med. Ctr. of Arlington Subsidiary, L.P., 714 S.W.3d 536 (Tex. 2025)"] }

/-! ## The report -/

/-- Benavides is identified as the surgeon who did the C-section. -/
def identification : Part := { identifiesDefendant := true }

/-- The counting standard during surgical procedures, and that the count
recorded as correct was not. -/
def countingStandard : Part := { statesStandardForRole := true, discussesElements := true }

/-- The conclusion: the hospital, "through its employees", breached. -/
def conclusion : Part := { discussesElements := true, attributesBreachToOthers := true }

def report : List Part := [identification, countingStandard, conclusion]

/-! ## The case under § 74.351

The dates are not in the opinion, which says only that the report was timely and
that Benavides moved after the time had expired. -/

#date "the claim was filed (assumed)" (date 2020 1 2)

/-- The report as served. It implicates Benavides if the reading above says so;
it ties no breach to him. -/
def served : TxLaw.Rules.CP.CommonClaims.Report :=
  { served := date 2020 3 2
    implicatesDefendant := implicates report == some true
    statesBreach := report.any (·.attributesBreach) }

def cantu : ReportCase :=
  { claim := { defendant := .physician, healthExpertNeeded := true, duringPatientCare := true }
    filed := date 2020 1 2
    answered := some (date 2020 2 3)
    reports := [served]
    objected := none
    decided := date 2020 9 1 }

/-- The order as entered: dismissal denied, thirty days to amend. -/
def order : Order :=
  { signed := date 2020 9 1
    actionFiled := date 2020 1 2
    motion := .healthCareDismissal
    outcome := .denied
    reportServed := !(curableReports cantu).isEmpty
    extensionGranted := true }

#rules identification report

#claim "Read as a whole, the report implicates Benavides" :
  implicates report = some true

#rejected "Court of appeals: the report does not implicate his conduct" :
  implicates report = some false

#claim "The court of appeals' part-by-part test comes out the other way on the same report" :
  partByPart report = false ∧ implicates report = some true

#rules cantu

#claim "It is a report: it qualifies to be cured" :
  isHealthCareLiabilityClaim cantu.claim = true ∧ curableReports cantu = [served]

#claim "Taken as tying no breach to him (the Court: \"perhaps\"), it is not yet adequate" :
  isAdequate cantu = false

#claim "Had he objected in time, a thirty-day extension was available" :
  dispose { cantu with objected := some (date 2020 3 9) } = .extensionAvailable

#claim "He did not object, so on the statute's waiver clause the motion had to be denied anyway" :
  objectionsWaived cantu = true ∧ dispose cantu = .motionDenied

#rejected "Court of appeals: dismissal with prejudice, with fees" :
  dispose cantu = .dismissedWithFees

#rules order

#claim "The order granting an extension for a served report is not appealable" :
  appealableByRight order = false

#rejected "Court of appeals: it had jurisdiction of the appeal" :
  appealableByRight order = true

#claim "Had no report been served at all, the denial would have been appealable" :
  appealableByRight { order with reportServed := false } = true

end Cases.Tex2026CantuVBenavides
