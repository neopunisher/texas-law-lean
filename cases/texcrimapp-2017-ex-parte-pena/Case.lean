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

#claim "Over 400 grams of cocaine with intent to deliver is a first degree felony (§ 481.112(f))" :
  HS.ControlledSubstanceDelivery.gradeOn committed offense.group offense.weight = some (some .first) ∧
  HS.ControlledSubstanceDelivery.subOn committed offense.group offense.weight = some .f

#claim "15 years is the statutory minimum" :
  (HS.ControlledSubstanceDelivery.punishedAsOn committed offense).map (·.min) = some (.years 15)

end Cases.ExPartePena
