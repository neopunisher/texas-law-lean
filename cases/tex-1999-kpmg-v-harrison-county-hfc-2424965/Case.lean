import TxLaw.Cases.Harness
import TxLaw.Rules.CP.CivilLimitations
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-1999-kpmg-v-harrison-county-hfc-2424965/case.md`, formalized. -/

namespace Cases.C2424965

#date "the latest accrual day (HCH's suit against the trustee)" (date 1993 2 1)

def negligence : CP.CivilLimitations.Facts :=
  { claim := { action := .trespassInjuryToProperty }, start := ⟨1993, 2, 1⟩ }

def filed : CP.CivilLimitations.Date := ⟨1995, 7, 14⟩

#rules negligence

#claim "Negligence, including accounting malpractice, has a two-year period (§ 16.003(a))" :
  CP.CivilLimitations.period negligence.claim = some { years := 2, clock := .accrual }

#claim "HCH's negligence claim is time-barred" :
  (CP.CivilLimitations.lastDay negligence).map (fun d => decide (d < filed)) = some true

#rejected "REVERSED (court of appeals): the suit of 14 July 1995 was in time" :
  (CP.CivilLimitations.lastDay negligence).map (fun d => decide (filed ≤ d)) = some true

end Cases.C2424965
