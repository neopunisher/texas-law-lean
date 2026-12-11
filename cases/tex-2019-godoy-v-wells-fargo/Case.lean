import TxLaw.Cases.Harness
import TxLaw.Rules.CP.CivilLimitations
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-2019-godoy-v-wells-fargo/case.md`, formalized. -/

namespace Cases.GodoyVWellsFargo

#date "the deficiency claim accrued (foreclosure sale, November 2011)" (date 2011 11 1)

/-- The deficiency suit on Godoy's guaranty, which the court placed under
§ 16.004(a)(3) ("debt") once the Property Code's two-year period was waived.
Sale "in November 2011": the 1st is used (the earliest, least favourable to
timeliness). -/
def deficiency : CP.CivilLimitations.Facts :=
  { claim := { action := .debt },
    start := ⟨2011, 11, 1⟩, accrues := none, personalAction := true, disabilities := [] }

/-- "Wells Fargo sued Godoy to recover the deficiency in June 2015"; the 30th
is used (the latest). -/
def filed : CP.CivilLimitations.Date := ⟨2015, 6, 30⟩

#rules deficiency

#claim "The four-year statute for suits to collect debts applies (§ 16.004(a)(3))" :
  CP.CivilLimitations.period deficiency.claim = some { years := 4, clock := .accrual }

#claim "Wells Fargo sued within the four-year period; limitations did not bar the suit" :
  (CP.CivilLimitations.lastDay deficiency).map (fun d => decide (filed ≤ d)) = some true

end Cases.GodoyVWellsFargo
