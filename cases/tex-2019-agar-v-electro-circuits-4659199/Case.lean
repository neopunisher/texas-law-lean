import TxLaw.Cases.Harness
import TxLaw.Rules.CP.CivilLimitations
import TxLaw.Rules.CP.TheftLiabilityAct
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-2019-agar-v-electro-circuits-4659199/case.md`, formalized. -/

namespace Cases.C4659199

#date "the underlying torts had accrued (Agar's first suit)" (date 2008 4 3)

/-- A conspiracy claim, taking the kind of its underlying tort. -/
def underlying (a : CP.CivilLimitations.Action) : CP.CivilLimitations.Facts :=
  { claim := { action := a }, start := ⟨2008, 4, 3⟩ }

def conversion : CP.CivilLimitations.Facts := underlying .conversion
def tradeSecrets : CP.CivilLimitations.Facts := underlying .tradeSecrets
def fraud : CP.CivilLimitations.Facts := underlying .fraud
def fiduciary : CP.CivilLimitations.Facts := underlying .breachOfFiduciaryDuty

/-- Electro joined "in November 2011": the earliest and the latest day. -/
def joinedEarliest : CP.CivilLimitations.Date := ⟨2011, 11, 1⟩
def joinedLatest : CP.CivilLimitations.Date := ⟨2011, 11, 30⟩

/-- The direct theft claim against Electro, lost on no-evidence summary judgment. -/
def theftSuit : CP.TheftLiabilityAct.Facts := { defendantConduct := [], actual := 0 }

#rules conversion
#rules tradeSecrets
#rules fraud
#rules theftSuit

#claim "Conspiracy to convert: two-year statute, barred when Electro was added" :
  CP.CivilLimitations.period conversion.claim = some { years := 2, clock := .accrual } ∧
  (CP.CivilLimitations.lastDay conversion).map (fun d => decide (d < joinedEarliest)) = some true

#claim "Conspiracy to misappropriate trade secrets: three-year statute, barred" :
  CP.CivilLimitations.period tradeSecrets.claim = some { years := 3, clock := .discovery } ∧
  (CP.CivilLimitations.lastDay tradeSecrets).map (fun d => decide (d < joinedEarliest)) = some true

#claim "Conspiracy to commit fraud: four-year statute, not barred" :
  CP.CivilLimitations.period fraud.claim = some { years := 4, clock := .accrual } ∧
  (CP.CivilLimitations.lastDay fraud).map (fun d => decide (joinedLatest ≤ d)) = some true

#claim "Conspiracy to breach a fiduciary duty: four-year statute, not barred" :
  CP.CivilLimitations.period fiduciary.claim = some { years := 4, clock := .accrual } ∧
  (CP.CivilLimitations.lastDay fiduciary).map (fun d => decide (joinedLatest ≤ d)) = some true

#rejected "REVERSED (court of appeals): the conspiracy to commit fraud is barred by the two-year statute" :
  (CP.CivilLimitations.lastDay fraud).map (fun d => decide (d < joinedEarliest)) = some true

#claim "Electro prevailed on the theft claim and is awarded its fees of $64,307.44" :
  CP.TheftLiabilityAct.s5b theftSuit .defendant 64_307_44 = 64_307_44

#rejected "Agar: only a prevailing plaintiff may be awarded fees under § 134.005(b)" :
  CP.TheftLiabilityAct.s5b theftSuit .defendant 64_307_44 = 0

end Cases.C4659199
