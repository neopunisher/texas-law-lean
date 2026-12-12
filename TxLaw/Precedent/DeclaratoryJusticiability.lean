import TxLaw.Authority

/-!
# A justiciable controversy for a declaratory judgment

*Bonham State Bank v. Beadle*, 907 S.W.2d 465, 467 (Tex. 1995): a declaratory
judgment is appropriate only if there is a justiciable controversy (a real and
substantial conflict of tangible interests, not a theoretical dispute) that the
declaration will resolve. Whether a dispute is genuine is the court's
judgment and is an input. The statute's purpose is in
`TxLaw.Rules.CP.DeclaratoryJudgmentPurpose`.
-/

namespace TxLaw.Precedent.DeclaratoryJusticiability

open TxLaw.Authority

def bonham : Node :=
  { key := "907_SW2d_465", kind := .precedent
    cite := "Bonham State Bank v. Beadle, 907 S.W.2d 465, 467 (Tex. 1995)"
    supplies := "A declaratory judgment needs a real and substantial conflict of tangible interests that the declaration will resolve."
    source := "data/raw/scotx/precedents/907_SW2d_465.txt"
    words := "there must exist a real and substantial controversy involving genuine conflict of tangible interests and not merely a theoretical dispute."
    restsOn := ["CP-37.002"]
    alsoRelies := ["Tex. Ass'n of Bus. v. Tex. Air Control Bd., 852 S.W.2d 440, 446 (Tex. 1993)",
      "Bexar-Medina-Atascosa Cntys. WCID No. 1 v. Medina Lake Prot. Ass'n, 640 S.W.2d 778 (Tex. App.—San Antonio 1982, writ ref'd n.r.e.)"] }

structure Controversy where
  /-- There is a genuine conflict between the parties. -/
  genuineConflict : Bool
  /-- It concerns tangible interests. -/
  tangibleInterests : Bool
  /-- The declaration sought would resolve it. -/
  declarationWouldResolve : Bool
  deriving DecidableEq, Repr

def justiciable (c : Controversy) : Bool :=
  c.genuineConflict && c.tangibleInterests && c.declarationWouldResolve

/-- Dismissal of the claim for want of jurisdiction is proper. -/
def dismissalForWantOfJurisdictionProper (c : Controversy) : Bool := !justiciable c

theorem theoretical_dispute_dismissed (t r : Bool) :
    dismissalForWantOfJurisdictionProper
      { genuineConflict := false, tangibleInterests := t, declarationWouldResolve := r } = true := rfl

theorem useless_declaration_dismissed (c : Controversy) (h : c.declarationWouldResolve = false) :
    dismissalForWantOfJurisdictionProper c = true := by
  simp [dismissalForWantOfJurisdictionProper, justiciable, h]

end TxLaw.Precedent.DeclaratoryJusticiability
