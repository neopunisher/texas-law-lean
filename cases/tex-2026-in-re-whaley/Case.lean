import TxLaw.Cases.Harness
import TxLaw.Precedent.Mandamus
import TxLaw.Precedent.NewTrial
open TxLaw.Rules TxLaw.Cases TxLaw.Precedent

/-! The facts of `cases/tex-2026-in-re-whaley/case.md`, formalized. -/

namespace Cases.Tex2026InReWhaley

def node : TxLaw.Authority.Node :=
  { key := "tex-2026-in-re-whaley", kind := .decision
    cite := "In re Whaley, No. 26-0025 (Tex. Dec. 4, 2026) (per curiam)"
    supplies := "A new-trial order that calls hotly disputed expert evidence undisputed lacks record support and must be withdrawn by mandamus; a doctor's general acceptance of responsibility is not an admission of liability."
    source := "data/raw/scotx/2026-12-04/txt/260025pc.txt"
    words := "Because the record does not support the trial court’s reasons for granting a new trial, the court abused its discretion in doing so."
    restsOn := ["674_SW3d_289", "290_SW3d_204", "116_SW3d_757", "529_SW3d_447",
      "827_SW2d_833", "148_SW3d_124"] }

#date "the surgery" (date 2022 8 2)

/-! ### What the evidence compelled -/

/-- Duty and foreseeability are not discussed as disputed. Breach and causation
were: Dr. Parvizi and Dr. Morrey testified that not operating was proper, and
Dr. Parvizi that the fracture had healed. -/
def evidence : NewTrial.Negligence :=
  { duty := ⟨true, false⟩
    breach := ⟨true, true⟩
    causeInFact := ⟨true, true⟩
    foreseeability := ⟨true, false⟩ }

#rules evidence

#claim "The jury could rationally answer 'no'" : NewTrial.noAnswerRational evidence = true
#rejected "Trial court: undisputed evidence established negligence and proximate cause" :
  NewTrial.conclusive evidence = true

/-! ### The new-trial order -/

/-- The order's ground: the verdict ignores undisputed facts. Facial validity
is assumed, as the Court assumed it; the record bears the ground out only if the
evidence really was undisputed. -/
def reason : NewTrial.Reason :=
  { facial := true
    recordSupports := NewTrial.conclusive evidence }

#rules reason

#claim "The order's reason does not survive review of the merits" :
  NewTrial.carries reason = false

/-! ### The writ -/

def review : Mandamus.Facts := NewTrial.mandamusFacts reason

#rules review

#claim "Mandamus is conditionally granted: withdraw the order and render on the verdict" :
  Mandamus.writIssues review = true
#rejected "Court of appeals: no mandamus" : Mandamus.writIssues review = false

end Cases.Tex2026InReWhaley
