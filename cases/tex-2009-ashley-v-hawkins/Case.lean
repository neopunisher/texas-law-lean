import TxLaw.Cases.Harness
import TxLaw.Rules.CP.CivilLimitations
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-2009-ashley-v-hawkins/case.md`, formalized. -/

namespace Cases.AshleyVHawkins

#date "the claim accrued (the collision)" (date 2003 5 31)

def claim : CP.CivilLimitations.Facts :=
  { claim := { action := .personalInjury },
    start := ⟨2003, 5, 31⟩, accrues := none, personalAction := true, disabilities := [] }

def filed : CP.CivilLimitations.Date := ⟨2005, 4, 1⟩
def served : CP.CivilLimitations.Date := ⟨2006, 5, 10⟩

#rules claim

#claim "Two-year period for personal injury (§ 16.003(a))" :
  CP.CivilLimitations.period claim.claim = some { years := 2, clock := .accrual }

#claim "Hawkins was required to file suit and serve Ashley by May 31, 2005" :
  CP.CivilLimitations.lastDay claim = some ⟨2005, 5, 31⟩

#claim "Petition filed April 1, 2005, within the period" :
  (CP.CivilLimitations.lastDay claim).map (fun d => decide (filed ≤ d)) = some true

#claim "Service on May 10, 2006 came after the period expired" :
  (CP.CivilLimitations.lastDay claim).map (fun d => decide (d < served)) = some true

end Cases.AshleyVHawkins
