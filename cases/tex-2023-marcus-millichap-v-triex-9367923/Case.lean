import TxLaw.Cases.Harness
import TxLaw.Rules.CP.CivilLimitations
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-2023-marcus-millichap-v-triex-9367923/case.md`, formalized. -/

namespace Cases.C9367923

#date "the claims accrued at the latest (the tenant's default)" (date 2012 12 1)

def fiduciary : CP.CivilLimitations.Facts :=
  { claim := { action := .breachOfFiduciaryDuty }, start := ⟨2012, 12, 1⟩ }

def fraud : CP.CivilLimitations.Facts :=
  { claim := { action := .fraud }, start := ⟨2012, 12, 1⟩ }

def added : CP.CivilLimitations.Date := ⟨2017, 3, 1⟩

#rules fiduciary
#rules fraud

#claim "Four-year period for breach of fiduciary duty (§ 16.004(a)(5))" :
  CP.CivilLimitations.period fiduciary.claim = some { years := 4, clock := .accrual }

#claim "The fiduciary claim added in March 2017 was barred" :
  (CP.CivilLimitations.lastDay fiduciary).map (fun d => decide (added ≤ d)) = some false

#claim "The fraud claim added in March 2017 was barred" :
  (CP.CivilLimitations.lastDay fraud).map (fun d => decide (added ≤ d)) = some false

#rejected "REVERSED (court of appeals): the fiduciary claim added in March 2017 was not shown to be late" :
  (CP.CivilLimitations.lastDay fiduciary).map (fun d => decide (added ≤ d)) = some true

end Cases.C9367923
