import TxLaw.Authority
import TxLaw.Rules.CP.CommonClaims

/-!
# Health care liability: an absent report and a deficient one

CPRC § 74.351 itself is computed in `Rules/CP/CommonClaims` (`dispose`,
`curableReports`, `objectionsWaived`). There, whether a report "implicates" a
defendant is an input. This module computes it from the parts of the report.

* *Ogletree v. Matthews*, 262 S.W.3d 316 (Tex. 2007): a deficient, curable
  report is not an absent one.
* *Scoresby v. Santillan*, 346 S.W.3d 546 (Tex. 2011): the minimum for a cure
  extension.
* *Loaisiga v. Cerda*, 379 S.W.3d 248 (Tex. 2012): below that minimum there is
  no report (not on disk; taken from *Cantu*).
* *Baty v. Futrell*, 543 S.W.3d 689 (Tex. 2018): the report is read whole.
* *Cantu v. Benavides* (Tex. Dec. 4, 2026): naming the defendant as the surgeon
  and stating the surgical standard implicates him, though the breach paragraph
  names only the hospital.
-/

namespace TxLaw.Precedent.ExpertReport

open TxLaw.Authority

def cp74351 : Node :=
  { key := "CP-74.351", kind := .statute
    cite := "Tex. Civ. Prac. & Rem. Code § 74.351"
    supplies := "A health care liability claimant must serve an expert report in time or be dismissed with prejudice; a deficient report may get one 30-day cure."
    source := "data/derived/text/CP.jsonl"
    words := "(c) If an expert report has not been served within the period specified by Subsection (a) because elements of the report are found deficient, the court may grant one 30-day extension to the claimant in order to cure the deficiency." }

def ogletree : Node :=
  { key := "262_SW3d_316", kind := .precedent
    cite := "Ogletree v. Matthews, 262 S.W.3d 316, 320 (Tex. 2007)"
    supplies := "The statute distinguishes an absent report from a deficient one and does not require dismissal for a deficient but curable report."
    source := "data/raw/scotx/precedents/262_SW3d_316.txt"
    words := "they do not mandate dismissal for deficient, but curable, reports."
    restsOn := ["CP-74.351"] }

def scoresby : Node :=
  { key := "346_SW3d_546", kind := .precedent
    cite := "Scoresby v. Santillan, 346 S.W.3d 546, 549, 557 (Tex. 2011)"
    supplies := "A cure extension may be granted when a timely report contains an expert's opinion that the claim has merit and implicates the defendant's conduct, and must be granted if the deficiencies are curable."
    source := "data/raw/scotx/precedents/346_SW3d_546.txt"
    words := "a thirty-day extension to cure deficiencies in an expert report may be granted if the report is served by the statutory deadline, if it contains the opinion of an individual with expertise that the claim has merit, and if the defendant’s conduct is implicated."
    restsOn := ["CP-74.351", "262_SW3d_316"] }

/-- Source: *Cantu*'s quotation of *Loaisiga*. -/
def loaisiga : Node :=
  { key := "379_SW3d_248", kind := .precedent
    cite := "Loaisiga v. Cerda, 379 S.W.3d 248, 260 (Tex. 2012)"
    supplies := "A document below Scoresby's minimum is not an expert report, and the claim must be dismissed on proper motion."
    source := "data/raw/scotx/2026-12-04/txt/251028.txt"
    words := "it is not an expert report under the statute, and the trial court must dismiss the plaintiff’s claims if the defendant has properly moved for dismissal."
    restsOn := ["346_SW3d_546"] }

def baty : Node :=
  { key := "543_SW3d_689", kind := .precedent
    cite := "Baty v. Futrell, 543 S.W.3d 689, 694 (Tex. 2018)"
    supplies := "An expert report is read in its entirety, not by isolated portions or sections."
    source := "data/raw/scotx/precedents/543_SW3d_689.txt"
    words := "courts must view the report in its entirety, rather than isolating specific portions or sections"
    restsOn := ["CP-74.351"] }

/-- One part of a report, as it bears on one defendant. -/
structure Part where
  /-- It identifies the defendant, by name or by role in the events. -/
  identifiesDefendant : Bool := false
  /-- It states the standard of care for what the defendant was doing. -/
  statesStandardForRole : Bool := false
  /-- It says what the standard of care, breach or causation is. -/
  discussesElements : Bool := false
  /-- It ties a breach to the defendant. -/
  attributesBreach : Bool := false
  /-- It ties a breach to someone else only. -/
  attributesBreachToOthers : Bool := false
  deriving DecidableEq, Repr

/-- Does the report, read whole, implicate the defendant's conduct? `some true`:
a breach is tied to him, or he is identified and the standard for his role is
stated (*Cantu*). `some false`: he appears nowhere. `none`: anything between,
which these cases do not decide. A claim that is only vicarious is judged by
the person whose conduct is complained of, not by this. -/
def implicates (report : List Part) : Option Bool :=
  if report.any (·.attributesBreach) ||
      (report.any (·.identifiesDefendant) && report.any (·.statesStandardForRole)) then
    some true
  else if !report.any (·.identifiesDefendant) then some false
  else none

/-- A later paragraph blaming someone else does not by itself negate the
implication (*Cantu*). This holds by construction: `Part` has no way to say the
defendant did nothing wrong, so nothing here speaks to a report that does. -/
theorem blaming_others_does_not_negate (a b : List Part) (h : implicates a = some true)
    (_ : ∀ p ∈ b, p.attributesBreachToOthers = true) :
    implicates (a ++ b) = some true := by
  unfold implicates at h ⊢
  split at h
  next hc =>
    refine ite_eq_left ?_
    simp only [List.any_append, Bool.or_eq_true, Bool.and_eq_true] at hc ⊢
    rcases hc with h1 | ⟨h2, h3⟩
    · exact Or.inl (Or.inl h1)
    · exact Or.inr ⟨Or.inl h2, Or.inl h3⟩
  next =>
    split at h <;> simp at h

/-- The test the court of appeals applied in *Cantu*, and the Court rejected:
the part discussing standard, breach and causation must itself identify the
defendant. -/
def partByPart (report : List Part) : Bool :=
  report.any fun p => p.discussesElements && p.identifiesDefendant

end TxLaw.Precedent.ExpertReport
