import TxLaw.Cases.Harness
import TxLaw.Rules.CP.CivilLimitations
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-2023-levinson-alcoser-v-el-pistolon-9407415/case.md`, formalized. -/

namespace Cases.C9407415

#date "the claims accrued (latest, June 2010)" (date 2010 6 30)

def negligence : CP.CivilLimitations.Facts :=
  { claim := { action := .trespassInjuryToProperty }, start := ⟨2010, 6, 30⟩ }

def contract : CP.CivilLimitations.Facts :=
  { claim := { action := .otherWithoutExpressPeriod }, start := ⟨2010, 6, 30⟩ }

/-- The second suit (the "2018 petition"), earliest day of 2018. -/
def refiled : CP.CivilLimitations.Date := ⟨2018, 1, 1⟩

#rules negligence
#rules contract

#claim "The negligence claim was out of time when refiled" :
  (CP.CivilLimitations.lastDay negligence).map (fun d => decide (refiled ≤ d)) = some false

#claim "The contract claim was out of time when refiled" :
  (CP.CivilLimitations.lastDay contract).map (fun d => decide (refiled ≤ d)) = some false

#rejected "REVERSED (court of appeals): the refiled negligence claim was timely" :
  (CP.CivilLimitations.lastDay negligence).map (fun d => decide (refiled ≤ d)) = some true

#rejected "REVERSED (court of appeals): the refiled contract claim was timely" :
  (CP.CivilLimitations.lastDay contract).map (fun d => decide (refiled ≤ d)) = some true

end Cases.C9407415
