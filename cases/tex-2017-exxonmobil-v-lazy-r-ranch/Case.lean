import TxLaw.Cases.Harness
import TxLaw.Rules.CP.CivilLimitations
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-2017-exxonmobil-v-lazy-r-ranch/case.md`, formalized. -/

namespace Cases.ExxonMobilVLazyRRanch

#date "the claims for the two abandoned sites accrued (contamination before 2005)" (date 2004 12 31)

/-- Contamination of the Ranch's land at the two long-abandoned batteries:
injury to real property, § 16.003(a) "trespass for injury to the estate or to
the property of another". The evidence was of contamination "before 2005" and
none after; 31 December 2004 is the latest accrual the opinion allows. -/
def abandonedSites : CP.CivilLimitations.Facts :=
  { claim := { action := .trespassInjuryToProperty },
    start := ⟨2004, 12, 31⟩, accrues := none, personalAction := true, disabilities := [] }

/-- "In October 2009, the Ranch sued"; 1 October is the earliest day. -/
def filed : CP.CivilLimitations.Date := ⟨2009, 10, 1⟩

#rules abandonedSites

#claim "Claims relating to the two abandoned sites are barred by limitations" :
  (CP.CivilLimitations.lastDay abandonedSites).map (fun d => decide (filed ≤ d)) = some false

#claim "Barred even under a four-year period (contamination more than four years before suit)" :
  decide (CP.CivilLimitations.yearsAfter abandonedSites.start 4 < filed) = true

end Cases.ExxonMobilVLazyRRanch
