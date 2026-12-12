import TxLaw.Authority
import TxLaw.Precedent.Mandamus
import TxLaw.Rules.GV.DismissalRuleDirective

/-!
# Texas Rule of Civil Procedure 91a: dismissing baseless causes of action

The rule, the exhibits it lets a court read (Rule 59), what a petition must
plead to survive it, its timetable, and mandamus from a ruling on it.

Sources: TRCP 45, 59 and 91a in `data/derived/text/TRCP.jsonl`; *Bethel v.
Quilling*, 595 S.W.3d 651 (Tex. 2020); *In re First Reserve Management*, 671
S.W.3d 653 (Tex. 2023); *In re Home Depot*, 735 S.W.3d 719 (Tex. 2026); *In re
Essex Insurance*, 450 S.W.3d 524 (Tex. 2014). Three decisions of 4 December
2026 use this module: *In re Liberty County Mutual* (Nos. 25-0880, 25-0932),
*In re Simon Property Group* (No. 26-0023) and *In re Ford Motor* (No.
25-0865).

Every judgment a court makes (whether pleaded facts would support an element,
whether an instrument is ambiguous, whether appeal is adequate) is an input.
-/

namespace TxLaw.CourtRules.Rule91a

open TxLaw.Authority
open TxLaw.Precedent

/-! ## Authorities -/

def trcp91a : Node :=
  { key := "TRCP-91a", kind := .courtRule
    cite := "Tex. R. Civ. P. 91a"
    supplies := "A cause of action with no basis in law or fact may be dismissed on motion, without evidence; no basis in law means the allegations, taken as true with reasonable inferences, do not entitle the claimant to the relief sought."
    source := "data/derived/text/TRCP.jsonl"
    words := "reasonably drawn from them, do not entitle the claimant to the relief sought."
    restsOn := ["GV-22.004"] }

def trcp59 : Node :=
  { key := "TRCP-59", kind := .courtRule
    cite := "Tex. R. Civ. P. 59"
    supplies := "Written instruments constituting the claim sued on or the matter set up in defense may be attached to a pleading and are then part of it for all purposes."
    source := "data/derived/text/TRCP.jsonl"
    words := "whole or in part, the claim sued on, or the matter set up in defense, may be made a part of the" }

def bethel : Node :=
  { key := "595_SW3d_651", kind := .precedent
    cite := "Bethel v. Quilling, Selander, Lownds, Winslett & Moser, P.C., 595 S.W.3d 651, 655-56 (Tex. 2020)"
    supplies := "Rule 91a limits the factual inquiry to the plaintiff's pleadings but not the legal inquiry, so an affirmative defense conclusively established by the petition's facts supports dismissal."
    source := "data/raw/scotx/precedents/595_SW3d_651.txt"
    words := "In sum, Rule 91a limits a court’s factual inquiry to the plaintiff’s pleadings but does not so limit the court’s legal inquiry."
    restsOn := ["TRCP-91a"]
    alsoRelies := ["City of Dallas v. Sanchez, 494 S.W.3d 722 (Tex. 2016)"] }

def firstReserve : Node :=
  { key := "671_SW3d_653", kind := .precedent
    cite := "In re First Reserve Mgmt., L.P., 671 S.W.3d 653, 661-63 (Tex. 2023)"
    supplies := "Fair notice is not enough against a Rule 91a motion: the petition must plead essential factual allegations sufficient to support a judgment if proven; legal accusations without facts fail."
    source := "data/raw/scotx/precedents/671_SW3d_653.txt"
    words := "legal accusations but no factual allegations to show a cause of action with a basis in law"
    restsOn := ["TRCP-91a"]
    alsoRelies := ["Kinder Morgan SACROC, LP v. Scurry County, 622 S.W.3d 835 (Tex. 2021)"] }

def homeDepot : Node :=
  { key := "735_SW3d_719__10861437", kind := .precedent
    cite := "In re Home Depot U.S.A., Inc., 735 S.W.3d 719, 721-26 (Tex. 2026)"
    supplies := "Without a legal duty there is no tort claim, and Rule 91a does not permit a court to infer misconduct without supporting factual allegations."
    source := "data/raw/scotx/precedents/735_SW3d_719__10861437.txt"
    words := "does not permit courts to infer misconduct absent supporting factual"
    restsOn := ["TRCP-91a"]
    alsoRelies := ["Graff v. Beard, 858 S.W.2d 918 (Tex. 1993)",
      "Greater Houston Transp. Co. v. Phillips, 801 S.W.2d 523 (Tex. 1990)"] }

def essex : Node :=
  { key := "450_SW3d_524", kind := .precedent
    cite := "In re Essex Ins. Co., 450 S.W.3d 524, 527-28 (Tex. 2014) (per curiam)"
    supplies := "Mandamus corrected a denied Rule 91a motion where the claim was barred and, given the conflict of interest and prejudice the suit would create, appeal was inadequate."
    source := "data/raw/scotx/precedents/450_SW3d_524.txt"
    words := "appropriate to spare the parties and the public the time and money spent on fatally flawed"
    restsOn := ["TRCP-91a", "827_SW2d_833", "148_SW3d_124"]
    alsoRelies := ["In re Team Rocket, L.P., 256 S.W.3d 257 (Tex. 2008)"] }

/-! ## Who may move, and how (91a.1, 91a.2) -/

/-- The motion, as far as 91a.1 and 91a.2 care about it. -/
structure Motion where
  /-- "a case brought under the Family Code" -/
  familyCodeCase : Bool := false
  /-- "a case governed by Chapter 14 of the Texas Civil Practice and Remedies Code" (inmate litigation) -/
  chapter14Case : Bool := false
  /-- The motion identifies each cause of action it is addressed to (91a.2). -/
  identifiesClaim : Bool := true
  /-- It states specifically the reasons (91a.2). -/
  statesReasons : Bool := true
  deriving DecidableEq, Repr

/-- 91a.1's two excluded kinds of case. -/
def available (m : Motion) : Bool := !m.familyCodeCase && !m.chapter14Case

/-- 91a.2's contents (the recital that it is made under the rule is assumed). -/
def proper (m : Motion) : Bool := m.identifiesClaim && m.statesReasons

/-! ## What the court may read (91a.6, Rule 59) -/

/-- Which side attached an exhibit. -/
inductive Side where
  | claimant
  | movant
  deriving DecidableEq, Repr

/-- A paper attached to, or filed with, a petition or answer. -/
structure Exhibit where
  /-- A note, account, bond, mortgage, record or other written instrument
  (contract, assignment, release, deed). -/
  writtenInstrument : Bool
  /-- It constitutes, in whole or part, the claim sued on or the matter set up in defense. -/
  claimOrDefense : Bool
  /-- Attached or filed and referred to as such, or copied into the pleading. -/
  attachedAndReferred : Bool
  attachedBy : Side
  /-- A party disputes its execution, terms or authenticity, not merely its legal
  effect. This bears only on the movant's exhibit: the claimant's own is part of
  the pleading of the cause of action, whose facts are taken as true (91a.1, 91a.6). -/
  factsDisputed : Bool := false
  /-- It is proof offered to contradict the pleaded facts (an affidavit, say). -/
  contradictsAllegations : Bool := false
  /-- It is ambiguous and the ambiguity can be resolved only by deciding disputed facts. -/
  ambiguousNeedingFacts : Bool := false
  deriving DecidableEq, Repr

/-- Rule 59: the only instruments that may be made exhibits to a pleading. -/
def rule59Exhibit (e : Exhibit) : Bool :=
  e.writtenInstrument && e.claimOrDefense && e.attachedAndReferred

/-- Whether the court may consider the exhibit on a Rule 91a motion, as *Liberty
County Mutual* (2026) reads 91a.6 with Rule 59: "any undisputed instrument
presented by either party". That a movant cannot take the claimant's own exhibit
out by disputing it is this project's reading of 91a.1 and 91a.6; the Court did
not decide the point. Three Justices dissented (see `mayConsiderPetitionOnly`). -/
def mayConsider (e : Exhibit) : Bool :=
  rule59Exhibit e && !e.contradictsAllegations &&
    (e.attachedBy == .claimant || !e.factsDisputed)

/-- The dissent's reading in *Liberty County Mutual*: "any pleading exhibits"
means exhibits to the pleading of the cause of action, not to the answer. -/
def mayConsiderPetitionOnly (e : Exhibit) : Bool :=
  mayConsider e && e.attachedBy == .claimant

/-- Whether the court may give the instrument dispositive legal effect: it may
consider it, and no fact question stands between the words and their meaning. -/
def givesLegalEffect (e : Exhibit) : Bool := mayConsider e && !e.ambiguousNeedingFacts

/-- Proof offered against the allegations is never considered, whoever attaches it. -/
theorem contradicting_proof_never (e : Exhibit) (h : e.contradictsAllegations = true) :
    givesLegalEffect e = false := by
  simp [givesLegalEffect, mayConsider, h]

/-- A dispute about execution, terms or authenticity takes the movant's
instrument out. -/
theorem disputed_instrument_waits (e : Exhibit) (hm : e.attachedBy = .movant)
    (h : e.factsDisputed = true) : givesLegalEffect e = false := by
  simp [givesLegalEffect, mayConsider, hm, h]

/-- An ambiguity that needs fact-finding defeats dismissal on the instrument. -/
theorem ambiguity_goes_to_discovery (e : Exhibit) (h : e.ambiguousNeedingFacts = true) :
    givesLegalEffect e = false := by
  simp [givesLegalEffect, h]

/-- The majority and the dissent part company only over the movant's exhibits. -/
theorem readings_differ_only_on_movant (e : Exhibit)
    (h : mayConsider e ≠ mayConsiderPetitionOnly e) : e.attachedBy = .movant := by
  cases hs : e.attachedBy with
  | movant => rfl
  | claimant => exact absurd (by simp [mayConsiderPetitionOnly, hs]) h

/-! ## The pleading test (91a.1, *First Reserve*) -/

/-- How a petition supports one element of a cause of action. -/
inductive Support where
  /-- Facts which, taken as true with reasonable inferences, would support the
  element if proven. Whether they would is the court's judgment. -/
  | facts
  /-- Only a legal conclusion, boilerplate, or a recitation of the element. -/
  | conclusion
  /-- Nothing. -/
  | silent
  deriving DecidableEq, Repr

/-- Only pleaded facts are credited. -/
def Support.credited (s : Support) : Bool := s == .facts

/-- A pleaded cause of action, as tested on a Rule 91a motion. -/
structure Claim where
  /-- One entry per element the claimant has to plead. -/
  elements : List Support
  /-- The pleadings (with any exhibit the court may consider) and the law
  establish a bar: an affirmative defense, a privilege, no legal duty, a
  statute. A question of law, decided on the motion. -/
  barEstablished : Bool := false
  /-- The claimant pleaded facts showing the established bar does not apply. -/
  barAvoided : Bool := false
  deriving DecidableEq, Repr

/-- A bar that the petition does not plead around. -/
def barred (c : Claim) : Bool := c.barEstablished && !c.barAvoided

/-- 91a.1 as *First Reserve* and *Simon* apply it: every element rests on pleaded
facts and no unavoided bar stands in the way. -/
def hasBasisInLaw (c : Claim) : Bool :=
  !c.elements.isEmpty && c.elements.all Support.credited && !barred c

/-- Whether the claim must be dismissed. The duty is nondiscretionary. The
second ground, no basis in fact ("no reasonable person could believe the facts
pleaded"), is an input. -/
def mustDismiss (m : Motion) (c : Claim) (noBasisInFact : Bool := false) : Bool :=
  available m && proper m && (!hasBasisInLaw c || noBasisInFact)

/-- One element unsupported by facts sinks the claim, whatever the rest says. -/
theorem missing_element_dismisses (c : Claim) (s : Support) (hs : s ∈ c.elements)
    (h : s.credited = false) : hasBasisInLaw c = false := by
  have : c.elements.all Support.credited = false := by
    rw [List.all_eq_false]
    exact ⟨s, hs, by simp [h]⟩
  simp [hasBasisInLaw, this]

/-- A bar the petition does not plead around defeats even a fully pleaded claim. -/
theorem bar_defeats_full_pleading (c : Claim) (h1 : c.barEstablished = true)
    (h2 : c.barAvoided = false) : hasBasisInLaw c = false := by
  simp [hasBasisInLaw, barred, h1, h2]

/-- Strip every legal conclusion from a petition. -/
def withoutConclusions (c : Claim) : Claim :=
  { c with elements := c.elements.map fun s => if s == .conclusion then .silent else s }

/-- Legal accusations add nothing: striking them never changes the result. -/
theorem accusations_add_nothing (c : Claim) :
    hasBasisInLaw (withoutConclusions c) = hasBasisInLaw c := by
  have key : ∀ l : List Support,
      (l.map fun s => if s == .conclusion then .silent else s).all Support.credited
        = l.all Support.credited := by
    intro l
    induction l with
    | nil => rfl
    | cons a t ih =>
      cases a <;> simp_all [Support.credited] <;> rfl
  simp only [hasBasisInLaw, withoutConclusions, barred, key, List.isEmpty_map]

/-- The excluded cases: no Family Code action is dismissed under this rule. -/
theorem family_code_never_dismissed (m : Motion) (c : Claim) (f : Bool)
    (h : m.familyCodeCase = true) : mustDismiss m c f = false := by
  simp [mustDismiss, available, h]

/-! ## The case as a whole -/

/-- Whether granting the motion would end the whole case against the movant. -/
def disposesOfCase (m : Motion) (cs : List Claim) : Bool := cs.all fun c => mustDismiss m c

/-- A remedy such as exemplary damages is not a claim: it survives only if some
claim does (*Simon*, note 6). -/
def remedySurvives (m : Motion) (cs : List Claim) : Bool := cs.any fun c => !mustDismiss m c

/-- When every claim goes, so does every remedy. -/
theorem no_claim_no_remedy (m : Motion) (cs : List Claim) (h : disposesOfCase m cs = true) :
    remedySurvives m cs = false := by
  simp only [disposesOfCase, List.all_eq_true] at h
  simp only [remedySurvives, List.any_eq_false]
  intro c hc
  simp [h c hc]

/-! ## The timetable (91a.3–91a.6) -/

/-- Days counted from a common day 0. -/
structure Timeline where
  /-- The first pleading containing the challenged claim is served on the movant. -/
  served : Nat
  /-- The motion is filed. -/
  filed : Nat
  /-- The hearing (oral or by submission). -/
  hearing : Nat
  /-- The court grants or denies. -/
  ruled : Nat
  deriving DecidableEq, Repr

/-- 91a.3(a), (b). -/
def timelyFiled (t : Timeline) : Bool :=
  decide (t.filed ≤ t.served + 60) && decide (t.filed + 21 ≤ t.hearing)

/-- 91a.3(c). -/
def timelyRuled (t : Timeline) : Bool := decide (t.ruled ≤ t.filed + 45)

/-- 91a.4: last day for a response. -/
def responseDue (t : Timeline) : Nat := t.hearing - 7

/-- 91a.5(a), (b): a nonsuit, amendment or withdrawal counts only if filed at
least 3 days before the hearing. -/
def beforeCutoff (t : Timeline) (day : Nat) : Bool := decide (day + 3 ≤ t.hearing)

/-- 91a.5(b), (d): an amended motion restarts the clocks only if the respondent
amended the claim in time. `amendedOn` is the day of the amendment, `none` if
there was none; `amendedMotionFiled` means an amended motion directed to the
amended claim was filed before the hearing, as (b) requires. -/
def amendedMotionRestarts (t : Timeline) (amendedOn : Option Nat) (amendedMotionFiled : Bool) :
    Bool :=
  amendedMotionFiled && match amendedOn with
    | none => false
    | some d => beforeCutoff t d

/-- With no amended pleading, nothing the movant files restarts the clocks
(*Ford*, note 4). -/
theorem no_amendment_no_restart (t : Timeline) (b : Bool) :
    amendedMotionRestarts t none b = false := by
  simp [amendedMotionRestarts]

/-- If the motion is timely and the ruling comes on or after the hearing and in
time, the hearing falls between days 21 and 45 after filing. -/
theorem hearing_window (t : Timeline) (h1 : timelyFiled t = true) (h2 : timelyRuled t = true)
    (h3 : t.hearing ≤ t.ruled) : t.filed + 21 ≤ t.hearing ∧ t.hearing ≤ t.filed + 45 := by
  simp only [timelyFiled, timelyRuled, Bool.and_eq_true, decide_eq_true_eq] at h1 h2
  exact ⟨h1.2, Nat.le_trans h3 h2⟩

/-- The rule as measured against Government Code § 22.004(g). -/
def asAdopted : TxLaw.Rules.GV.DismissalRuleDirective.DismissalRule :=
  { rulingDays := 45, reachesFamilyCode := false, takesEvidence := false }

theorem complies_with_directive :
    TxLaw.Rules.GV.DismissalRuleDirective.complies asAdopted = true := by decide

/-! ## Mandamus from the ruling -/

/-- The two requirements of *Walker* for an order on a Rule 91a motion. Denying a
motion that had to be granted misapplies the law; whether appeal is adequate
stays a judgment (*Prudential*), so it is an input. -/
def mandamusFacts (denied required benefitsOutweigh : Bool) : Mandamus.Facts :=
  { misappliedLaw := denied && required, benefitsOutweighDetriments := benefitsOutweigh }

/-- Whether the writ issues. -/
def mandamusIssues (denied required benefitsOutweigh : Bool) : Bool :=
  Mandamus.writIssues (mandamusFacts denied required benefitsOutweigh)

/-- Three things are needed: a denial, a motion that had to be granted, and an
inadequate appeal. -/
theorem mandamus_iff (d r b : Bool) :
    mandamusIssues d r b = true ↔ d = true ∧ r = true ∧ b = true := by
  cases d <;> cases r <;> cases b <;> decide

/-- Not "every denial of a Rule 91a motion should reach an appellate court on
mandamus review" (*Liberty County*): a wrong one with an adequate appeal does not. -/
theorem wrong_denial_alone_not_enough : mandamusIssues true true false = false := by decide

end TxLaw.CourtRules.Rule91a
