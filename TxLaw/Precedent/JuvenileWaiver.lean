import TxLaw.Authority
import TxLaw.Precedent.NoEvidenceReview

/-!
# A juvenile respondent who has turned 18

*In re N.J.A.*, 997 S.W.2d 554 (Tex. 1999): after 18 the juvenile court can
only transfer under § 54.02(j) or dismiss (§ 51.0412, added in 2001, now keeps
some proceedings alive). *Moore v. State*, 532 S.W.3d 400 (Tex. Crim. App.
2017): (j)(4)(A) sets no arbitrary deadline for the prosecutor. *In re J.J.T.*,
711 S.W.3d 687 (Tex. 2025): whether reasons were beyond the State's control is
for the juvenile court, delays beyond control may overcome the State's own, and
the order is reviewed for evidence and then for abuse of discretion.
-/

namespace TxLaw.Precedent.JuvenileWaiver

open TxLaw.Authority
open TxLaw.Precedent

def nja : Node :=
  { key := "997_SW2d_554", kind := .precedent
    cite := "In re N.J.A., 997 S.W.2d 554, 556 (Tex. 1999)"
    supplies := "Once a juvenile is 18, the juvenile court may transfer under § 54.02(j) or dismiss, and may not adjudicate."
    source := "data/raw/scotx/precedents/997_SW2d_554.txt"
    words := "such jurisdiction is limited to transferring the case under section 54.02(j) if all criteria are satisfied or to dismissing the case"
    restsOn := ["FA-54.02"] }

def moore : Node :=
  { key := "532_SW3d_400", kind := .precedent
    cite := "Moore v. State, 532 S.W.3d 400, 404 (Tex. Crim. App. 2017)"
    supplies := "Section 54.02(j)(4)(A) imposes no arbitrary deadline for prosecutorial action."
    source := "data/raw/scotx/precedents/532_SW3d_400.txt"
    words := "it does not impose ah arbitrary deadline for prosecutorial action."
    restsOn := ["FA-54.02", "997_SW2d_554"] }

def jjt : Node :=
  { key := "711_SW3d_687", kind := .precedent
    cite := "In re J.J.T., 711 S.W.3d 687, 695-98 (Tex. 2025)"
    supplies := "Reasons for delay beyond the State's control may overcome delays attributable to it, a fact-intensive finding for the juvenile court."
    source := "data/raw/scotx/precedents/711_SW3d_687.txt"
    words := "Reasons for delay beyond the state’s control may overcome delays attributable to the state."
    restsOn := ["FA-54.02", "532_SW3d_400"] }

inductive Course where
  | adjudicate
  | transferUnderJ
  | dismiss
  deriving DecidableEq, Repr

structure AfterEighteen where
  /-- § 51.0412: the court kept jurisdiction over a timely filed proceeding. -/
  retained : Bool
  /-- Every criterion of § 54.02(j) is met. -/
  criteriaMet : Bool
  deriving DecidableEq, Repr

/-- What the juvenile court may do with an 18-year-old respondent. -/
def mayTake (s : AfterEighteen) : Course → Bool
  | .adjudicate => s.retained
  | .transferUnderJ => s.criteriaMet
  | .dismiss => true

/-- The appellate review of a (j) transfer: the findings stand on the evidence,
and then the decision is no abuse of discretion. -/
structure Review where
  findings : NoEvidenceReview.Record
  abuseOfDiscretion : Bool
  deriving DecidableEq, Repr

def transferUpheld (r : Review) : Bool :=
  NoEvidenceReview.findingStands r.findings && !r.abuseOfDiscretion

/-- *N.J.A.*: without retention, no adjudication after 18. -/
theorem no_adjudication_without_retention (c : Bool) :
    mayTake { retained := false, criteriaMet := c } .adjudicate = false := rfl

theorem unsupported_finding_reversed (r : Review) (h : r.findings.completeAbsence = true) :
    transferUpheld r = false := by
  simp [transferUpheld, NoEvidenceReview.findingStands, NoEvidenceReview.legallyInsufficient, h]

end TxLaw.Precedent.JuvenileWaiver
