import TxLaw.Cases.Harness
import TxLaw.Rules.CP.CivilLimitations
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-1990-williams-v-khalaf-1497480/case.md`, formalized. -/

namespace Cases.C1497480

#date "the fraud claim accrued (September 1980)" (date 1980 9 17)

def fraudCounterclaim : CP.CivilLimitations.Facts :=
  { claim := { action := .fraud }, start := ⟨1980, 9, 17⟩ }

/-- The original counterclaim, "in October 1983" (latest day). -/
def counterclaimFiled : CP.CivilLimitations.Date := ⟨1983, 10, 31⟩

#rules fraudCounterclaim

#claim "The limitation period for fraud is four years" :
  CP.CivilLimitations.period fraudCounterclaim.claim = some { years := 4, clock := .accrual }

#rejected "REVERSED (court of appeals): fraud is under the two-year statute" :
  CP.CivilLimitations.period fraudCounterclaim.claim = some { years := 2, clock := .accrual }

#claim "The October 1983 counterclaim was within the fraud period" :
  (CP.CivilLimitations.lastDay fraudCounterclaim).map
    (fun d => decide (counterclaimFiled ≤ d)) = some true

end Cases.C1497480
