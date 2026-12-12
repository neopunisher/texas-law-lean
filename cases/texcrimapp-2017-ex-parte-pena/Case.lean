import TxLaw.Cases.Harness
import TxLaw.Rules.HS.ControlledSubstanceDelivery
open TxLaw.Rules TxLaw.Cases

/-! Ex parte Martin Pena, WR-84,073-01 (Tex. Crim. App. Nov. 15, 2017)
(Richardson, J., dissenting). See case.md. -/

namespace Cases.ExPartePena

#date "the offense was committed (traffic stop and arrest)" (date 2013 2 27)
def committed : Day := date 2013 2 27

/-- Pleaded to possession with intent to deliver cocaine "weighing at least 400
grams by aggregate weight"; 400 g is the bottom of the band pleaded. -/
def offense : HS.ControlledSubstanceDelivery.Facts :=
  { group := .pg1, conduct := .possessWithIntent, weight := 400_000, childPresent := false }

#rules offense committed

#disputed "Over 400 grams of cocaine with intent to deliver is a first degree felony (§ 481.112(f))"
    "the 2013 text of § 481.112(f) gave a range of years and named no degree; H.B. 6 (2023) added one" :
  HS.ControlledSubstanceDelivery.gradeOn committed offense.group offense.weight = some (some .first) ∧
  HS.ControlledSubstanceDelivery.subOn committed offense.group offense.weight = some .f

#claim "15 years is the statutory minimum" :
  (HS.ControlledSubstanceDelivery.punishedAsOn committed offense).map (·.min) = some (.years 15)

-- Version in force on the governing date (a test of `versionOn` against the effective
-- dates of the enrolled bills).
#claim "Governed by §§ 481.112–481.114 as in force from 1 September 2011 (version v2011)" :
  HS.ControlledSubstanceDelivery.versionOn committed = some .v2011

-- The same offense on either side of H.B. 6 (eff. 1 Sept 2023), which added "a felony
-- of the first degree" to § 481.112(f); the range (15 to 99 years or life) is unchanged.
#claim "The same 400 grams: no named degree on 31 August 2023, first degree from 1 September 2023 (H.B. 6)" :
  HS.ControlledSubstanceDelivery.gradeOn (date 2023 8 31) offense.group offense.weight = some none ∧
  HS.ControlledSubstanceDelivery.gradeOn (date 2023 9 1) offense.group offense.weight = some (some .first)

end Cases.ExPartePena
