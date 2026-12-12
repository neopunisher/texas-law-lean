import TxLaw.Cases.Harness
import TxLaw.Rules.CP.CivilLimitations
import TxLaw.Rules.CP.AdversePossessionPeriods
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-2011-bp-v-marshall-2829379/case.md`, formalized. -/

namespace Cases.C2829379

#date "the fraud was discoverable at the latest (October 1982)" (date 1982 10 31)

def fraud : CP.CivilLimitations.Facts :=
  { claim := { action := .fraud }, start := ⟨1982, 10, 31⟩ }

def intervened : CP.CivilLimitations.Date := ⟨2001, 1, 1⟩

#rules fraud

#claim "The Marshalls' fraud claim was time-barred" :
  (CP.CivilLimitations.lastDay fraud).map (fun d => decide (intervened ≤ d)) = some false

#rejected "REVERSED (court of appeals): the Marshalls' fraud claim was timely" :
  (CP.CivilLimitations.lastDay fraud).map (fun d => decide (intervened ≤ d)) = some true

/-! ### Wagner's adverse possession against Vaquillas -/

#date "Wagner's predecessor's possession began" (date 1981 4 13)

def wagner : CP.AdversePossessionPeriods.Facts :=
  { adverse := true, peaceable := true, cultivatesUsesEnjoys := true, paysTaxes := true,
    instrument := some { registered := true } }

/-- From 13 April 1981 to 1 January 1997. -/
def elapsed : CP.AdversePossessionPeriods.Elapsed := { years := 15, extraDays := 263 }

#rules wagner elapsed

#claim "The ten-year statute is met and had run" :
  (CP.AdversePossessionPeriods.s026a wagner &&
    CP.AdversePossessionPeriods.barredAfter 10 elapsed) = true

#claim "Wagner acquired title to the leasehold by adverse possession" :
  CP.AdversePossessionPeriods.acquiresTitle wagner elapsed = true

#rejected "REVERSED (court of appeals): Wagner did not acquire Vaquillas's interest" :
  CP.AdversePossessionPeriods.acquiresTitle wagner elapsed = false

end Cases.C2829379
