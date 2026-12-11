import TxLaw.Cases.Harness
import TxLaw.Rules.CP.CivilLimitations
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-2007-elledge-v-friberg-cooper/case.md`, formalized. -/

namespace Cases.ElledgeVFribergCooper

#date "the claim accrued (final invoice payment; latest day the opinion allows)" (date 2002 8 29)

/-- Unjust enrichment, which the court placed under § 16.003(a)'s "taking or
detaining the personal property of another". The final payment date is not
stated: suit was "more than two years but less than four years after the final
invoice payment", so 29 August 2002 is the latest it can be. -/
def unjustEnrichment : CP.CivilLimitations.Facts :=
  { claim := { action := .takingOrDetaining },
    start := ⟨2002, 8, 29⟩, accrues := none, personalAction := true, disabilities := [] }

def filed : CP.CivilLimitations.Date := ⟨2004, 8, 30⟩

#rules unjustEnrichment

#claim "Unjust enrichment claims are governed by the two-year statute (§ 16.003)" :
  CP.CivilLimitations.period unjustEnrichment.claim = some { years := 2, clock := .accrual }

#claim "Friberg-Cooper's claims are time-barred" :
  (CP.CivilLimitations.lastDay unjustEnrichment).map (fun d => decide (filed ≤ d)) = some false

#rejected "REVERSED (court of appeals): the suit was timely" :
  (CP.CivilLimitations.lastDay unjustEnrichment).map (fun d => decide (filed ≤ d)) = some true

#claim "Court of appeals' characterization, for comparison: a 'debt' has four years (§ 16.004(a)(3))" :
  CP.CivilLimitations.period { action := .debt } = some { years := 4, clock := .accrual }

end Cases.ElledgeVFribergCooper
