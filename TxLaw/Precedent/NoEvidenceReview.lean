import TxLaw.Authority

/-!
# Legal sufficiency ("no evidence") review

*Crosstex North Texas Pipeline, L.P. v. Gardiner*, 505 S.W.3d 580, 613 (Tex.
2016), states the four ways a finding fails; *In re K.M.L.*, 443 S.W.3d 101,
112 (Tex. 2014), states the test from the other side: more than a scintilla of
evidence upholds it. Whether the evidence is more than a scintilla is the
reviewing court's judgment and is an input.
-/

namespace TxLaw.Precedent.NoEvidenceReview

open TxLaw.Authority

def crosstex : Node :=
  { key := "505_SW3d_580", kind := .precedent
    cite := "Crosstex N. Tex. Pipeline, L.P. v. Gardiner, 505 S.W.3d 580, 613 (Tex. 2016)"
    supplies := "Evidence is legally insufficient on a complete absence of evidence of a vital fact, incompetent evidence only, no more than a scintilla, or conclusive proof of the opposite."
    source := "data/raw/scotx/precedents/505_SW3d_580.txt"
    words := "Evidence is legally insufficient to support a jury finding when (1) the record discloses a complete absence of evidence of a vital fact;"
    alsoRelies := ["Uniroyal Goodrich Tire Co. v. Martinez, 977 S.W.2d 328 (Tex. 1998)",
      "City of Keller v. Wilson, 168 S.W.3d 802 (Tex. 2005)"] }

def kml : Node :=
  { key := "443_SW3d_101", kind := .precedent
    cite := "In re K.M.L., 443 S.W.3d 101, 112 (Tex. 2014)"
    supplies := "A finding supported by more than a scintilla of evidence survives legal-sufficiency review."
    source := "data/raw/scotx/precedents/443_SW3d_101.txt"
    words := "standard of review upholds a finding supported by “[a]nything more than a scintilla of evidence.”"
    alsoRelies := ["Formosa Plastics Corp. U.S.A. v. Presidio Eng'rs & Contractors, Inc., 960 S.W.2d 41 (Tex. 1998)"] }

/-- The record on one vital fact, as the reviewing court reads it. -/
structure Record where
  /-- (1): there is no evidence of the fact at all. -/
  completeAbsence : Bool := false
  /-- (2): rules of law or evidence bar giving weight to the only evidence. -/
  onlyEvidenceBarred : Bool := false
  /-- (3): the evidence is no more than a scintilla. -/
  noMoreThanScintilla : Bool := false
  /-- (4): the evidence conclusively establishes the opposite. -/
  conclusivelyOpposite : Bool := false
  deriving DecidableEq, Repr

/-- *Crosstex*: any one of the four. -/
def legallyInsufficient (r : Record) : Bool :=
  r.completeAbsence || r.onlyEvidenceBarred || r.noMoreThanScintilla || r.conclusivelyOpposite

/-- The finding stands. -/
def findingStands (r : Record) : Bool := !legallyInsufficient r

/-- More than a scintilla is needed (*K.M.L.*) but is not enough by itself: the
opposite may still be conclusively proved. -/
theorem stands_needs_more_than_scintilla (r : Record) (h : findingStands r = true) :
    r.noMoreThanScintilla = false := by
  cases r with
  | mk a b c d => cases c <;> simp_all [findingStands, legallyInsufficient]

theorem scintilla_not_enough : findingStands { noMoreThanScintilla := true } = false := by decide

theorem conclusive_opposite_defeats (r : Record) (h : r.conclusivelyOpposite = true) :
    findingStands r = false := by
  simp [findingStands, legallyInsufficient, h]

end TxLaw.Precedent.NoEvidenceReview
