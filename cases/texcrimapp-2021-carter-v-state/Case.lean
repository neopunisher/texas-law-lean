import TxLaw.Cases.Harness
import TxLaw.Rules.HS.ControlledSubstanceDelivery
open TxLaw.Rules TxLaw.Cases

/-! Carter v. State, PD-0575-19 (Tex. Crim. App. Mar. 31, 2021). See case.md. -/

namespace Cases.CarterVState

#date "the offense was committed (not stated; 2017, about two years after the 2015 amendment)" (date 2017 1 1)
def committed : Day := date 2017 1 1

/-- Indicted for possessing with intent to deliver a Penalty Group 2-A
substance (fluoro-ADB) "400 grams or more"; 400 g is the bottom of that band. -/
def offense : HS.ControlledSubstanceDelivery.Facts :=
  { group := .pg2A, conduct := .possessWithIntent, weight := 400_000, childPresent := false }

#rules offense committed

#claim "The band is § 481.113(e)" :
  HS.ControlledSubstanceDelivery.subOn committed offense.group offense.weight = some .e

#claim "A sentence of 90 years and a $100,000 fine is within the range" :
  (HS.ControlledSubstanceDelivery.punishedAsOn committed offense).map (fun r =>
    HS.ControlledSubstanceDelivery.termAtMost r.min (.years 90) &&
    HS.ControlledSubstanceDelivery.termAtMost (.years 90) r.max && decide (100_000 ≤ r.fine)) = some true

-- Version in force on the governing date (a test of `versionOn` against the effective
-- dates of the enrolled bills).
#claim "Governed by §§ 481.112–481.114 as in force from 1 September 2011 (version v2011)" :
  HS.ControlledSubstanceDelivery.versionOn committed = some .v2011

end Cases.CarterVState
