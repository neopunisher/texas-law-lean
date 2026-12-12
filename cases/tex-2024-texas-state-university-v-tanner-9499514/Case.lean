import TxLaw.Cases.Harness
import TxLaw.Rules.CP.CivilLimitations
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-2024-texas-state-university-v-tanner-9499514/case.md`, formalized. -/

namespace Cases.C9499514

#date "the claim accrued (the injury)" (date 2014 10 4)

def claim : CP.CivilLimitations.Facts :=
  { claim := { action := .personalInjury }, start := ⟨2014, 10, 4⟩ }

def filed : CP.CivilLimitations.Date := ⟨2016, 9, 29⟩
def servedUniversity : CP.CivilLimitations.Date := ⟨2020, 5, 20⟩

#rules claim

#claim "The two-year period ran out on 4 October 2016" :
  CP.CivilLimitations.lastDay claim = some ⟨2016, 10, 4⟩

#claim "The petition of 29 September 2016 was filed within the period" :
  (CP.CivilLimitations.lastDay claim).map (fun d => decide (filed ≤ d)) = some true

#claim "Service on the University on 20 May 2020 came after limitations had run" :
  (CP.CivilLimitations.lastDay claim).map (fun d => decide (d < servedUniversity)) = some true

end Cases.C9499514
