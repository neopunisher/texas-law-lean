import TxLaw.Authority
import TxLaw.Precedent.Standing

/-!
# A jurisdictional defect: amend, remand or dismiss

* *Texas Dep't of Parks & Wildlife v. Miranda*, 133 S.W.3d 217 (Tex. 2004): the
  plaintiff must plead facts affirmatively showing jurisdiction; pleadings that
  neither show nor negate it get a chance to amend.
* *Harris County v. Annab*, 547 S.W.3d 609 (Tex. 2018): a defect first raised on
  appeal gets a remand unless the record conclusively negates jurisdiction, the
  plaintiff had a full and fair chance to fix it, or could not fix it.
-/

namespace TxLaw.Precedent.JurisdictionalPleading

open TxLaw.Authority

def miranda : Node :=
  { key := "133_SW3d_217", kind := .precedent
    cite := "Tex. Dep't of Parks & Wildlife v. Miranda, 133 S.W.3d 217, 226-27 (Tex. 2004)"
    supplies := "Pleadings that neither affirmatively show nor affirmatively negate jurisdiction entitle the plaintiff to amend."
    source := "data/raw/scotx/precedents/133_SW3d_217.txt"
    words := "but do not affirmatively demonstrate incurable defects in jurisdiction, the issue is one of pleading sufficiency"
    restsOn := ["852_SW2d_440"] }

def annab : Node :=
  { key := "547_SW3d_609", kind := .precedent
    cite := "Harris County v. Annab, 547 S.W.3d 609, 616 (Tex. 2018)"
    supplies := "Jurisdiction first challenged on appeal: remand, unless it is conclusively negated, the plaintiff had a full and fair chance, or could not show it."
    source := "data/raw/scotx/precedents/547_SW3d_609.txt"
    words := "When a defendant raises a jurisdictional argument for the first time on appeal, remand may"
    alsoRelies := ["Rusk State Hosp. v. Black, 392 S.W.3d 88 (Tex. 2012)"] }

/-- What the pleadings do for jurisdiction. -/
inductive Pleadings where
  | demonstrate
  /-- Neither show nor negate it. -/
  | insufficient
  /-- Affirmatively negate it: an incurable defect. -/
  | negate
  deriving DecidableEq, Repr

inductive Course where
  | proceed
  | allowAmendment
  | dismiss
  deriving DecidableEq, Repr

/-- *Miranda*. -/
def onPlea : Pleadings → Course
  | .demonstrate => .proceed
  | .insufficient => .allowAmendment
  | .negate => .dismiss

/-- The state of a jurisdictional defect raised for the first time on appeal. -/
structure NewDefect where
  recordConclusivelyNegates : Bool
  /-- The plaintiff had a full and fair opportunity in the trial court to
  develop the record and amend. -/
  hadFullAndFairChance : Bool
  couldNotShowOnRemand : Bool
  deriving DecidableEq, Repr

/-- *Annab*. `allowAmendment` is the remand. -/
def onAppeal (d : NewDefect) : Course :=
  if d.recordConclusivelyNegates || d.hadFullAndFairChance || d.couldNotShowOnRemand then .dismiss
  else .allowAmendment

/-- **Only an incurable defect dismisses without leave to amend.** -/
theorem dismiss_only_if_negated (p : Pleadings) (h : onPlea p = .dismiss) : p = .negate := by
  cases p <;> simp_all [onPlea]

/-- **A plaintiff who never had notice**, with a curable record, is remanded. -/
theorem no_notice_remand (d : NewDefect) (h1 : d.recordConclusivelyNegates = false)
    (h2 : d.hadFullAndFairChance = false) (h3 : d.couldNotShowOnRemand = false) :
    onAppeal d = .allowAmendment := by
  simp [onAppeal, h1, h2, h3]

end TxLaw.Precedent.JurisdictionalPleading
