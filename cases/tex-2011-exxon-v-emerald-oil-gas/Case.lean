import TxLaw.Cases.Harness
import TxLaw.Rules.CP.CivilLimitations
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-2011-exxon-v-emerald-oil-gas/case.md`, formalized. -/

namespace Cases.ExxonVEmeraldOilGas

/-! ### The royalty owners' (the Miesches') second waste claim -/

#date "the waste claim accrued (the June 8, 1994 report)" (date 1994 6 8)

/-- Waste: injury to the leasehold estate, § 16.003(a) "trespass for injury to
the estate or to the property of another" (the court applied § 16.003(a)). -/
def waste : CP.CivilLimitations.Facts :=
  { claim := { action := .trespassInjuryToProperty },
    start := ⟨1994, 6, 8⟩, accrues := none, personalAction := true, disabilities := [] }

/-- The Miesches intervened "in August and September 1996"; the earliest day
of August is used, which favours timeliness. -/
def intervened : CP.CivilLimitations.Date := ⟨1996, 8, 1⟩

#rules waste

#claim "Two-year period for the waste claim (§ 16.003(a))" :
  CP.CivilLimitations.period waste.claim = some { years := 2, clock := .accrual }

#claim "The waste claim was untimely: limitations ran by June 8, 1996" :
  CP.CivilLimitations.lastDay waste = some ⟨1996, 6, 8⟩

#claim "The waste claim was time-barred when the Miesches intervened in August 1996" :
  (CP.CivilLimitations.lastDay waste).map (fun d => decide (intervened ≤ d)) = some false

#rejected "REVERSED (court of appeals): the waste claim, filed summer 1996, was timely" :
  (CP.CivilLimitations.lastDay waste).map (fun d => decide (intervened ≤ d)) = some true

/-! ### Emerald's fraud claim -/

#claim "Fraud has a four-year limitations period (§ 16.004(a)(4))" :
  CP.CivilLimitations.period { action := .fraud } = some { years := 4, clock := .accrual }

end Cases.ExxonVEmeraldOilGas
