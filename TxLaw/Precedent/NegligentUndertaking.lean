import TxLaw.Authority

/-!
# Negligent undertaking: the duty a volunteer takes on

*Elephant Insurance v. Kenyon*, 644 S.W.3d 137 (Tex. 2022), following
*Torrington v. Stutzman*, 46 S.W.3d 829 (Tex. 2000): no duty to be a good
Samaritan, but one arises from undertaking services known to be necessary for
another's protection when carelessness increases the risk of physical harm, or
harm results from reliance. *First Reserve* (671 S.W.3d at 660) adds that only
an affirmative course of action, not an omission, is an undertaking.
-/

namespace TxLaw.Precedent.NegligentUndertaking

open TxLaw.Authority

def kenyon : Node :=
  { key := "644_SW3d_137", kind := .precedent
    cite := "Elephant Ins. Co. v. Kenyon, 644 S.W.3d 137, 151-52 (Tex. 2022)"
    supplies := "An undertaking to protect creates a duty only if the failure to use reasonable care increases the risk of physical harm or harm results from reliance."
    source := "data/raw/scotx/precedents/644_SW3d_137.txt"
    words := "increases the risk of physical harm or (2) harm results"
    restsOn := ["671_SW3d_653"]
    alsoRelies := ["Torrington Co. v. Stutzman, 46 S.W.3d 829 (Tex. 2000)"] }

/-- What the defendant took on and what came of it. -/
structure Undertaking where
  /-- Services it knew or should have known were necessary to protect the other's
  person or things. -/
  servicesForProtection : Bool
  /-- An affirmative course of action, not an omission. -/
  affirmativeAct : Bool
  /-- Carelessness left the plaintiff worse off than if nothing had been undertaken. -/
  increasedRisk : Bool
  /-- Harm came of the plaintiff's reliance on the undertaking. -/
  relianceHarm : Bool
  deriving DecidableEq, Repr

def duty (u : Undertaking) : Bool :=
  u.servicesForProtection && u.affirmativeAct && (u.increasedRisk || u.relianceHarm)

/-- Failing to reduce a risk someone else created is not increasing it: without
increased risk or reliance there is no duty, whatever was promised. -/
theorem failing_to_reduce_is_no_duty (u : Undertaking) (h1 : u.increasedRisk = false)
    (h2 : u.relianceHarm = false) : duty u = false := by
  simp [duty, h1, h2]

/-- An omission is not an undertaking. -/
theorem omission_no_duty (u : Undertaking) (h : u.affirmativeAct = false) : duty u = false := by
  simp [duty, h]

end TxLaw.Precedent.NegligentUndertaking
