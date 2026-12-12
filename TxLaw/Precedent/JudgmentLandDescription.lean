import TxLaw.Authority

/-!
# How well a judgment must describe land, and what follows if it does not

*Zobel v. Slim*, 576 S.W.2d 362, 369 (Tex. 1978): an officer executing a writ
of possession must be able to locate the tract without exercising judicial
functions. *Zobel* held that the judgment's metes and bounds had no basis in
the record, and remanded for a new trial, the trial court having also erred in
refusing the plaintiffs' further deeds. *Orleans Harbour* (4 December 2026)
held a description that does not follow the stipulated boundary inadequate, and
that where the record does fix every line the judgment is modified instead of
retried (`remedy`).
-/

namespace TxLaw.Precedent.JudgmentLandDescription

open TxLaw.Authority

def zobel : Node :=
  { key := "576_SW2d_362", kind := .precedent
    cite := "Zobel v. Slim, 576 S.W.2d 362, 369 (Tex. 1978)"
    supplies := "A judgment must identify land so that an officer executing a writ of possession can locate it without exercising judicial functions."
    source := "data/raw/scotx/precedents/576_SW2d_362.txt"
    words := "the judgment in a trespass to try title case must so identify the land that an officer charged with the duty of executing a writ of possession can locate the property without exercising judicial functions."
    alsoRelies := ["Permian Oil Co. v. Smith, 73 S.W.2d 490 (Tex. 1934)",
      "Smith v. Griffin, 116 S.W.2d 1064 (Tex. 1938)"] }

structure Judgment where
  /-- An officer can locate the tract with reasonable certainty, deciding
  nothing. -/
  officerCanLocate : Bool
  /-- The parties stipulated a boundary. -/
  boundaryStipulated : Bool := false
  /-- The description runs along the stipulated boundary. -/
  usesStipulatedBoundary : Bool := false
  deriving DecidableEq, Repr

/-- The description is sufficient. -/
def adequate (j : Judgment) : Bool :=
  j.officerCanLocate && (!j.boundaryStipulated || j.usesStipulatedBoundary)

/-- What the record itself shows about the tract. -/
structure Record where
  /-- The shared boundary is fixed (stipulated or proved). -/
  boundaryFixed : Bool
  /-- The tract's other limit is fixed (proved or conceded). -/
  otherLimitFixed : Bool
  /-- Sufficient evidence of every element of the claim for that tract. -/
  claimSupported : Bool
  deriving DecidableEq, Repr

inductive Remedy where
  | affirm
  | modifyDescription
  | newTrial
  deriving DecidableEq, Repr

def remedy (j : Judgment) (r : Record) : Remedy :=
  if adequate j then .affirm
  else if r.boundaryFixed && r.otherLimitFixed && r.claimSupported then .modifyDescription
  else .newTrial

/-- A judgment that departs from a stipulated boundary is inadequate whether or
not an officer could follow it: the departure is the ground *Orleans Harbour*
gave. -/
theorem wrong_line_inadequate (b : Bool) :
    adequate { officerCanLocate := b, boundaryStipulated := true } = false := by
  cases b <;> rfl

/-- An inadequate description is never affirmed. -/
theorem inadequate_not_affirmed (j : Judgment) (r : Record) (h : adequate j = false) :
    remedy j r ≠ .affirm := by
  unfold remedy; rw [h]; simp; split <;> simp

/-- With nothing tying the description to the ground, as in *Zobel*, the claim is
tried again. -/
theorem zobel_new_trial :
    remedy { officerCanLocate := false }
      { boundaryFixed := false, otherLimitFixed := false, claimSupported := false } = .newTrial := by
  decide

end TxLaw.Precedent.JudgmentLandDescription
