import TxLaw.Authority

/-!
# Summary judgment on an interested witness's affidavit

*Trico Technologies Corp. v. Montiel*, 949 S.W.2d 308, 310 (Tex. 1997).
Whether an affidavit is clear, positive, direct and credible is the court's
judgment; each quality is an input.
-/

namespace TxLaw.Precedent.InterestedWitnessAffidavit

open TxLaw.Authority

def trico : Node :=
  { key := "949_SW2d_308", kind := .precedent
    cite := "Trico Techs. Corp. v. Montiel, 949 S.W.2d 308, 310 (Tex. 1997)"
    supplies := "An interested witness's uncontroverted affidavit supports summary judgment if clear, positive, direct, credible, free from contradictions and readily controvertible."
    source := "data/raw/scotx/precedents/949_SW2d_308.txt"
    words := "Summary judgment based on the uncontroverted affidavit of an interested witness is proper if the evidence is clear, positive, direct, otherwise credible, free from contradictions and inconsistencies, and could have been readily controverted."
    alsoRelies := ["Republic Nat'l Leasing Corp. v. Schindler, 717 S.W.2d 606, 607 (Tex. 1986)",
      "Tex. R. Civ. P. 166a"] }

structure Affidavit where
  controverted : Bool := false
  clearPositiveDirect : Bool
  otherwiseCredible : Bool
  freeFromContradictions : Bool
  readilyControvertible : Bool
  deriving DecidableEq, Repr

/-- The affidavit can carry a summary judgment. -/
def supportsSummaryJudgment (a : Affidavit) : Bool :=
  !a.controverted && a.clearPositiveDirect && a.otherwiseCredible && a.freeFromContradictions
    && a.readilyControvertible

theorem contradiction_defeats (a : Affidavit) (h : a.freeFromContradictions = false) :
    supportsSummaryJudgment a = false := by
  simp [supportsSummaryJudgment, h]

end TxLaw.Precedent.InterestedWitnessAffidavit
