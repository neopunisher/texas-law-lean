import TxLaw.Cases.Harness
import TxLaw.Rules.CP.CivilLimitations
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-2023-ferrer-v-almanza-9395652/case.md`, formalized. -/

namespace Cases.C9395652

#date "the claim accrued (the collision, latest day of February 2017)" (date 2017 2 28)

def claim : CP.CivilLimitations.Facts :=
  { claim := { action := .personalInjury }, start := ⟨2017, 2, 28⟩ }

/-- The amendment naming Isabella, "May 2019" (earliest day). -/
def amended : CP.CivilLimitations.Date := ⟨2019, 5, 1⟩

#rules claim

#claim "Two-year period for personal injury (§ 16.003(a))" :
  CP.CivilLimitations.period claim.claim = some { years := 2, clock := .accrual }

#claim "Naming Isabella in May 2019 came after the two-year period ran" :
  (CP.CivilLimitations.lastDay claim).map (fun d => decide (amended ≤ d)) = some false

end Cases.C9395652
