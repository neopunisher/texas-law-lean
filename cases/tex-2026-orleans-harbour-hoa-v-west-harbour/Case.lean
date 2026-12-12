import TxLaw.Cases.Harness
import TxLaw.Precedent.EasementByEstoppel
import TxLaw.Precedent.NoEvidenceReview
import TxLaw.Precedent.JudgmentLandDescription
import TxLaw.Precedent.DeclaratoryJusticiability
import TxLaw.Rules.CP.DeclaratoryJudgmentPurpose
open TxLaw.Rules TxLaw.Cases TxLaw.Precedent

/-! Orleans Harbour Homeowners Ass'n v. West Harbour, LLC, No. 24-1063 (Tex.
Dec. 4, 2026). The facts of `case.md`, formalized. -/

namespace Cases.Tex2026OrleansHarbour

def node : TxLaw.Authority.Node :=
  { key := "tex-2026-orleans-harbour-hoa-v-west-harbour", kind := .decision
    cite := "Orleans Harbour Homeowners Ass'n v. West Harbour, LLC, No. 24-1063 (Tex. Dec. 4, 2026)"
    supplies := "An easement by estoppel needs no seller/purchaser relationship and reaches only the use represented; a wrong land description is modified, not retried, when the record fixes every line and supports the claim."
    source := "data/raw/scotx/2026-12-04/txt/241063.txt"
    words := "We hold that such a relationship is not required and disapprove of the court of appeals cases suggesting that the absence of a seller/purchaser relationship, alone, defeats a claim of easement by estoppel."
    restsOn := ["Boerschig_2026_WL_1468464", "343_SW3d_536", "505_SW3d_580", "576_SW2d_362",
      "907_SW2d_465", "CP-37.002"]
    alsoRelies := ["Huynh v. Blanchard, 694 S.W.3d 648, 673 (Tex. 2024)",
      "Morath v. Tex. Taxpayer & Student Fairness Coal., 490 S.W.3d 826, 885 (Tex. 2016)"] }

#date "the Depwes' representation at the 1987 meeting (day not stated)" (date 1987 1 1)

/-! ## The easement over the peninsula strip -/

/-- Lot 34 was never bought from Lot 35's owners. -/
def hoa : EasementByEstoppel.Claim :=
  { represented := true, believed := true, reliedToDetriment := true, sellerPurchaser := false }

/-- What was represented (water access), what the members did in reliance
(access and recreation), and what West Harbour had notice of in 2018. -/
def strip : EasementByEstoppel.Scope :=
  { represented := [.accessToWater]
    usedInReliance := [.accessToWater, .generalRecreation]
    landSold := true
    purchaserNotice := [.accessToWater] }

#rules hoa strip

#claim "The HOA has an easement by estoppel although no sale links the two lots" :
  EasementByEstoppel.established hoa = true ∧ hoa.sellerPurchaser = false

#rejected "Court of appeals (following Scott v. Cannon): no seller/purchaser relationship, so no easement" :
  EasementByEstoppel.established hoa = false

#claim "The rule the court of appeals was bound to apply would have defeated the claim" :
  EasementByEstoppel.existsUnderThirdCourt hoa = false

#claim "The easement reaches access to Lake Austin, against West Harbour as purchaser" :
  EasementByEstoppel.within strip .accessToWater = true

#rejected "Trial court: the easement includes general recreational use" :
  EasementByEstoppel.within strip .generalRecreation = true

/-! ## The driveway judgment -/

/-- The attached Delta Land Survey departs from the stipulated line, and does not
say which fence line it follows. It gives a full metes and bounds description;
the Court's ground is the stipulated line, not that an officer could not follow
the survey. -/
def judgment : JudgmentLandDescription.Judgment :=
  { officerCanLocate := true, boundaryStipulated := true, usesStipulatedBoundary := false }

/-- The stipulated boundary and the conceded 2014 fence line, with evidence of
adverse possession between them. -/
def record : JudgmentLandDescription.Record :=
  { boundaryFixed := true, otherLimitFixed := true, claimSupported := true }

#rules judgment record

#claim "The judgment is modified, not retried" :
  JudgmentLandDescription.remedy judgment record = .modifyDescription

#rejected "Court of appeals: the adverse possession claim must be tried again" :
  JudgmentLandDescription.remedy judgment record = .newTrial

#rejected "HOA: the surveys' difference is negligible, so the judgment suffices" :
  JudgmentLandDescription.adequate judgment = true

/-! ## West Harbour's boundary counterclaim -/

/-- The line's location decided what the HOA got, and the judgment itself used
the wrong one. -/
def boundary : DeclaratoryJusticiability.Controversy :=
  { genuineConflict := true, tangibleInterests := true, declarationWouldResolve := true }

#rules boundary

#claim "Dismissing the counterclaim for want of jurisdiction was error" :
  DeclaratoryJusticiability.dismissalForWantOfJurisdictionProper boundary = false

end Cases.Tex2026OrleansHarbour
