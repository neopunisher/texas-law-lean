import TxLaw.Cases.Harness
import TxLaw.Rules.CP.CivilLimitations
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-2006-via-net-v-tig-3008459/case.md`, formalized. -/

namespace Cases.C3008459

#date "the contract was breached (February 1997)" (date 1997 2 28)

def fromBreach : CP.CivilLimitations.Facts :=
  { claim := { action := .debt }, start := ⟨1997, 2, 28⟩ }

/-- The same claim counted from receipt of the insurer's denial. -/
def fromDenial : CP.CivilLimitations.Facts :=
  { claim := { action := .debt }, start := ⟨1997, 12, 9⟩ }

def filed : CP.CivilLimitations.Date := ⟨2001, 12, 7⟩

#rules fromBreach

#claim "Four-year period (§ 16.004(a)(3))" :
  CP.CivilLimitations.period fromBreach.claim = some { years := 4, clock := .accrual }

#claim "Filed more than four years after the breach: barred" :
  (CP.CivilLimitations.lastDay fromBreach).map (fun d => decide (filed ≤ d)) = some false

#claim "Filed less than four years after coverage was denied" :
  (CP.CivilLimitations.lastDay fromDenial).map (fun d => decide (filed ≤ d)) = some true

#rejected "REVERSED (court of appeals): counted from the breach, the suit may still be timely" :
  (CP.CivilLimitations.lastDay fromBreach).map (fun d => decide (filed ≤ d)) = some true

end Cases.C3008459
