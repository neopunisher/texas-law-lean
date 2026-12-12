import TxLaw.Authority

/-!
# Default judgment against one who has appeared, and appearance through a non-lawyer

* *In re Guardianship of Fairley*, 650 S.W.3d 372 (Tex. 2022): what a general
  appearance is.
* *LBL Oil v. International Power Services*, 777 S.W.2d 390 (Tex. 1989): one who
  has appeared is entitled to notice of the trial setting.
* *Schoendienst v. Haug*, 399 S.W.3d 313 (Tex. App.—Austin 2013): that includes
  a hearing on a motion for default judgment.
* *Mabon v. Afri-Carib*, 369 S.W.3d 809 (Tex. 2012): a default without that
  notice denies due process.
* *Kinder Morgan v. Scurry County*, 622 S.W.3d 835 (Tex. 2021), and *Unger Texas
  Stone v. Deere Credit*, 735 S.W.3d 917 (Tex. App.—Eastland 2026): a
  non-lawyer's filing for an entity is defective, not void.
* *DOC Properties v. EWC Franchise* (Tex. Dec. 4, 2026): so is a non-lawyer's
  appearance in person, where the court and the other side acknowledged it.
-/

namespace TxLaw.Precedent.DefaultJudgment

open TxLaw.Authority

def fairley : Node :=
  { key := "650_SW3d_372__6448461", kind := .precedent
    cite := "In re Guardianship of Fairley, 650 S.W.3d 372, 386 (Tex. 2022)"
    supplies := "A general appearance: invoking the court's judgment on a question other than jurisdiction, recognizing that an action is pending, or seeking affirmative action. Mere presence is not one."
    source := "data/raw/scotx/precedents/650_SW3d_372__6448461.txt"
    words := "a party enters a general appearance when it (1) invokes the judgment of the court on any question other than the court’s jurisdiction, (2) recognizes by its acts that an action is properly pending, or (3) seeks affirmative action from the court." }

def lblOil : Node :=
  { key := "777_SW2d_390", kind := .precedent
    cite := "LBL Oil Co. v. Int'l Power Servs., Inc., 777 S.W.2d 390, 390-91 (Tex. 1989) (per curiam)"
    supplies := "A defendant who has appeared is entitled to notice of the trial setting as a matter of due process."
    source := "data/raw/scotx/precedents/777_SW2d_390.txt"
    words := "Once a defendant has made an appearance in a cause, he is entitled to notice of the trial setting as a matter of due"
    alsoRelies := ["U.S. Const. amend. XIV (due process)"] }

def schoendienst : Node :=
  { key := "399_SW3d_313", kind := .precedent
    cite := "Schoendienst v. Haug, 399 S.W.3d 313, 316 (Tex. App.—Austin 2013, no pet.)"
    supplies := "A defendant who has answered or appeared is entitled to notice of any trial setting, including a hearing on a motion for default judgment."
    source := "data/raw/scotx/precedents/399_SW3d_313.txt"
    words := "if the defendant has answered or “appeared” in some manner, due process thereafter entitles the defendant to notice of any trial setting—and that includes a hearing on a motion for default judgment."
    restsOn := ["777_SW2d_390"] }

def mabon : Node :=
  { key := "369_SW3d_809", kind := .precedent
    cite := "Mabon Ltd. v. Afri-Carib Enters., Inc., 369 S.W.3d 809, 813-14 (Tex. 2012) (per curiam)"
    supplies := "A post-answer default against a defendant who had no notice of the setting denies due process; a bill-of-review plaintiff who proves no notice and no fault need not prove a meritorious defense or that fraud, accident or official mistake kept it from being made."
    source := "data/raw/scotx/precedents/369_SW3d_809.txt"
    words := "Entry of a post-answer default judgment against a defendant who did not receive notice of the trial setting or dispositive hearing constitutes a denial of due process"
    restsOn := ["777_SW2d_390"] }

def kinderMorgan : Node :=
  { key := "622_SW3d_835", kind := .precedent
    cite := "Kinder Morgan SACROC, LP v. Scurry County, 622 S.W.3d 835, 846 (Tex. 2021)"
    supplies := "Court documents filed by a non-lawyer for a litigant are defective but not void and may be effective for some purposes (stated in passing, about a lawyer's authority)."
    source := "data/raw/scotx/precedents/622_SW3d_835.txt"
    words := "court documents filed by a nonlawyer on behalf of a litigant are considered to be “defective but not void, and may be effective for certain purposes"
    alsoRelies := ["Rabb Int'l, Inc. v. SHL Thai Food Serv., LLC, 346 S.W.3d 208 (Tex. App.—Houston [14th Dist.] 2011, no pet.)"] }

def unger : Node :=
  { key := "735_SW3d_917", kind := .precedent
    cite := "Unger Tex. Stone, LP v. Deere Credit, Inc., 735 S.W.3d 917, 926 (Tex. App.—Eastland 2026, no pet.)"
    supplies := "A non-lawyer's answer for an entity, though arguably defective, prevents a default judgment against it."
    source := "data/raw/scotx/precedents/735_SW3d_917.txt"
    words := "an answer that is filed by a non-attorney on behalf of an entity, although arguably defective, is neither void nor insufficient and may be effective and constitute an answer on behalf of the entity for purposes of preventing the trial court from granting a default judgment against the entity."
    restsOn := ["777_SW2d_390"]
    alsoRelies := ["Rhojo Enters., LLC v. Stevens, 540 S.W.3d 621 (Tex. App.—Beaumont 2018)",
      "Guadalupe Econ. Servs. Corp. v. Dehoyos, 183 S.W.3d 712 (Tex. App.—Austin 2005)"] }

/-! ## Appearance -/

/-- What was done. All `false`: the party, or its lawyer, was merely present. -/
structure Conduct where
  /-- Invoked the court's judgment on a question other than its jurisdiction. -/
  invokesJudgment : Bool := false
  /-- Recognized by its acts that an action is properly pending. -/
  recognizesAction : Bool := false
  /-- Sought affirmative action from the court. -/
  seeksAffirmativeRelief : Bool := false
  deriving DecidableEq, Repr

/-- *Fairley*'s three-part test. -/
def generalAppearance (c : Conduct) : Bool :=
  c.invokesJudgment || c.recognizesAction || c.seeksAffirmativeRelief

/-- An act on a defendant's behalf. -/
structure Participation where
  /-- The defendant is a company or other entity. `false`: a natural person who
  acted for himself. (A non-lawyer acting for another natural person is outside
  this module.) -/
  entity : Bool
  /-- A licensed attorney acted. -/
  byAttorney : Bool := false
  /-- It was a filing, not an appearance in person. -/
  written : Bool := false
  conduct : Conduct
  /-- The court recognized that the person was there for the defendant. -/
  acknowledged : Bool := false
  /-- The other side objected to that. -/
  objected : Bool := false
  deriving DecidableEq, Repr

/-- Did the defendant appear, for the purpose of being entitled to notice?
`none`: a non-lawyer in person for an entity, without the court's
acknowledgment or over objection, which these cases do not decide. -/
def appears (p : Participation) : Option Bool :=
  if !generalAppearance p.conduct then some false
  else if !p.entity || p.byAttorney || p.written then some true
  else if p.acknowledged && !p.objected then some true
  else none

/-- The court of appeals' view in *DOC*: a non-attorney representative cannot
appear for an LLC, and "[a]n attempt to do so has no legal effect". The Court
called this "partly true": a written answer is effective. -/
def noLegalEffectView (p : Participation) : Bool :=
  generalAppearance p.conduct && (!p.entity || p.byAttorney)

/-! ## Notice -/

/-- After the appearance, what happened before the default. -/
structure Default where
  /-- Notice of the hearing or setting at which it was rendered. -/
  noticeGiven : Bool
  /-- The lack of notice was the defendant's own fault or negligence. -/
  ownFault : Bool := false
  deriving DecidableEq, Repr

/-- Does the want of notice defeat the default? `some false` means only that it
does not do so on this ground. -/
def defeatedForWantOfNotice (appeared : Option Bool) (d : Default) : Option Bool :=
  match appeared with
  | some a => some (a && !d.noticeGiven && !d.ownFault)
  | none => none

/-- With no objection to an acknowledged representative, the two views differ
exactly where a non-lawyer acted for an entity, in person or in writing. -/
theorem views_differ (p : Participation) (hc : generalAppearance p.conduct = true)
    (ha : p.acknowledged = true) (ho : p.objected = false) :
    appears p = some true ∧
      (noLegalEffectView p = false ↔ p.entity = true ∧ p.byAttorney = false) := by
  constructor
  · simp [appears, hc, ha, ho]
  · cases he : p.entity <;> cases hb : p.byAttorney <;>
      simp [noLegalEffectView, hc, he, hb]

end TxLaw.Precedent.DefaultJudgment
