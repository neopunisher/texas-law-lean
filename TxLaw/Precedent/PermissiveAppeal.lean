import TxLaw.CourtRules.PermissiveAppealOrder
import TxLaw.Rules.CP.AppellateJurisdiction

/-!
# The permissive interlocutory appeal, § 51.014(d) and (h)

The statute is computed by `Rules/CP/AppellateJurisdiction` (`d_mayBePermitted`,
`h_mayDirectAcceptance`). This module adds what the Supreme Court has said
around it:

* when a court of appeals refused a permitted appeal that met the statute, the
  Court could once only decide the merits itself or deny the petition
  (*Sabre Travel*, 567 S.W.3d 725 (Tex. 2019), as *Shumway* recounts it); since
  2023 it may also direct the court of appeals to accept the appeal;
* it ordinarily does not decide in the first instance what the court of appeals
  did not (*In re K.N.*, 741 S.W.3d 165 (Tex. 2026));
* an order need not take a position on the controlling question to "involve" it
  (*KamKane v. City of Gholson*, Tex. Dec. 4, 2026).
-/

namespace TxLaw.Precedent.PermissiveAppeal

open TxLaw.Authority TxLaw.Rules TxLaw.Rules.CP.AppellateJurisdiction

def cp51014 : Node :=
  { key := "CP-51.014", kind := .statute
    cite := "Tex. Civ. Prac. & Rem. Code § 51.014"
    supplies := "Which interlocutory orders may be appealed, when a trial court may permit an appeal from another, and the Supreme Court's review of a refusal to accept it."
    source := "data/derived/text/CP.jsonl"
    words := "(1) the order to be appealed involves a controlling question of law as to which there is a substantial ground for difference of opinion; and (2) an immediate appeal from the order may materially advance the ultimate termination of the litigation." }

/-- Source: the Dec. 4 opinion in *Shumway* for what *Sabre* left open. -/
def sabre : Node :=
  { key := "567_SW3d_725", kind := .precedent
    cite := "Sabre Travel Int'l, Ltd. v. Deutsche Lufthansa AG, 567 S.W.3d 725, 734-36 (Tex. 2019)"
    supplies := "When a court of appeals refused a permitted appeal that met the statute, the Supreme Court could decide the merits in the first instance or deny the petition."
    source := "data/raw/scotx/2026-12-04/txt/251128pc.txt"
    words := "our options were limited to taking up the merits in the first instance or denying the petition"
    restsOn := ["CP-51.014"] }

def inReKN : Node :=
  { key := "741_SW3d_165", kind := .precedent
    cite := "In re K.N., 741 S.W.3d 165, 179 (Tex. 2026)"
    supplies := "When the court of appeals has declined to consider an issue, the Supreme Court typically declines to decide it in the first instance."
    source := "data/raw/scotx/precedents/741_SW3d_165.txt"
    words := "this Court typically declines to do so in the first instance"
    alsoRelies := ["Coventry Ct., LLC v. Downs of Hillcrest Residential Ass'n, 728 S.W.3d 711, 715 (Tex. 2026)",
      "City of San Antonio v. Realme, 731 S.W.3d 342, 355 (Tex. 2026)",
      "In re Troy S. Poe Tr., 646 S.W.3d 771, 780-81 (Tex. 2022)"] }

/-! ## "Involves" the controlling question -/

/-- An order that a party wants to appeal, seen from the controlling question of
law. -/
structure OrderOnQuestion where
  /-- The order decides something (it grants or denies some request). -/
  decidesSomething : Bool
  /-- It states an answer to the controlling question. -/
  takesPosition : Bool
  /-- Summary judgment was sought on the basis of the controlling question. -/
  summaryJudgmentSoughtOnIt : Bool := false
  /-- The order denies that summary judgment, with or without saying why. -/
  deniesSummaryJudgment : Bool := false
  deriving DecidableEq, Repr

/-- Does the order "involve" the question, § 51.014(d)(1)? `none`: the cases
here do not say (an order that neither answers the question nor denies summary
judgment sought on it). -/
def involves (o : OrderOnQuestion) : Option Bool :=
  if !o.decidesSomething then some false
  else if o.takesPosition then some true
  else if o.summaryJudgmentSoughtOnIt && o.deniesSummaryJudgment then some true
  else none

/-- The test the court of appeals used in *KamKane*, which the statute does not
contain: a substantive ruling on the question. -/
def substantiveRulingTest (o : OrderOnQuestion) : Bool := o.decidesSomething && o.takesPosition

/-- Every order that passes the rejected test passes the right one. -/
theorem ruling_suffices (o : OrderOnQuestion) (h : substantiveRulingTest o = true) :
    involves o = some true := by
  simp only [substantiveRulingTest, Bool.and_eq_true] at h
  simp [involves, h.1, h.2]

/-- But a ruling on the question is not needed: an unexplained denial of summary
judgment sought on it involves it. -/
theorem ruling_not_needed :
    ∃ o : OrderOnQuestion, involves o = some true ∧ substantiveRulingTest o = false :=
  ⟨{ decidesSomething := true, takesPosition := false, summaryJudgmentSoughtOnIt := true,
     deniesSummaryJudgment := true }, by decide⟩

/-! ## What the Supreme Court may do with a refused appeal -/

inductive Response where
  | denyPetition
  /-- Decide the certified question itself, in the first instance. -/
  | decideMerits
  /-- § 51.014(h): direct the court of appeals to accept the appeal. -/
  | directAcceptance
  deriving DecidableEq, Repr

/-- The courses open on a petition from a refusal. `applied` is the day the
application was filed in the court of appeals ((h) governs applications filed
from September 1, 2023). -/
def options (p : Permissive) (applied : Day) : List Response :=
  [.denyPetition] ++
  (if d_mayBePermitted p then [.decideMerits] else []) ++
  (if h_mayDirectAcceptance p applied then [.directAcceptance] else [])

/-- On a petition the Court takes up, the course ordinary practice points to
(*K.N.*, *Shumway*): direct acceptance, unless there is a reason to decide the
merits first. `none` where direction is not open (the statute is not met, or the
application predates September 1, 2023). Whether to take up the petition at all
is discretionary and is not computed. -/
def ordinaryCourse (p : Permissive) (applied : Day) (reasonToDecideMerits : Bool) :
    Option Response :=
  if (options p applied).contains .directAcceptance then
    some (if reasonToDecideMerits then .decideMerits else .directAcceptance)
  else none

/-- Before § 51.014(h) there was no direction to accept. -/
theorem no_direction_before_2023 (p : Permissive) (applied : Day)
    (h : ¬ date 2023 9 1 ≤ applied) : Response.directAcceptance ∉ options p applied := by
  have hh : h_mayDirectAcceptance p applied = false := by
    simp [h_mayDirectAcceptance, h]
  cases hd : d_mayBePermitted p <;> simp [options, hh, hd]

/-- If the statute is not met, the Court can only deny. -/
theorem not_met_only_deny (p : Permissive) (applied : Day) (h : d_mayBePermitted p = false) :
    options p applied = [.denyPetition] := by
  simp [options, h, h_mayDirectAcceptance]

end TxLaw.Precedent.PermissiveAppeal
