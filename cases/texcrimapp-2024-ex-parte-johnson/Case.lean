import TxLaw.Cases.Harness
import TxLaw.Rules.HS.ControlledSubstanceDelivery
import TxLaw.Rules.HS.ControlledSubstancePossession
open TxLaw.Rules TxLaw.Cases

/-! Ex parte Stanley Lee Johnson, WR-95,630-01 (Tex. Crim. App. June 19, 2024)
(Keller, P.J., dissenting). See case.md. -/

namespace Cases.ExParteJohnson

#date "the offense was committed (not stated; plea in 2006)" (date 2006 1 1)
def committed : Day := date 2006 1 1

/-- As charged: possession with intent to deliver "4 grams or more but less
than 200 grams" of PCP; 4 grams is the bottom of the charged band. -/
def charged : HS.ControlledSubstanceDelivery.Facts :=
  { group := .pg1, conduct := .possessWithIntent, weight := 4_000, childPresent := false }

/-- As later tested: "2.518 plus or minus .026 grams" (about 2.5 g). -/
def tested : HS.ControlledSubstanceDelivery.Facts :=
  { charged with weight := 2_518 }

#rules charged committed
#rules tested committed
#rules HS.ControlledSubstancePossession.Group.pg1 tested.weight

#claim "Charged offense (4–200 g PCP with intent to deliver) is a first degree felony (§ 481.112(d))" :
  HS.ControlledSubstanceDelivery.gradeOn committed charged.group charged.weight = some (some .first)

#claim "Its punishment range is 5 to 99 years or life (Penal Code § 12.32(a))" :
  (HS.ControlledSubstanceDelivery.punishedAsOn committed charged).map (·.min) = some (.years 5) ∧
  (HS.ControlledSubstanceDelivery.punishedAsOn committed charged).map (·.max) = some .life

#claim "Plea offense (possession of 4–200 g, intent abandoned) is a second degree felony (§ 481.115(d))" :
  HS.ControlledSubstancePossession.grade .pg1 charged.weight = .second

#claim "Possession of the tested 2.5 g is a third degree felony (§ 481.115(c))" :
  HS.ControlledSubstancePossession.grade .pg1 tested.weight = .third

#claim "Possession with intent to deliver the tested 2.5 g is a second degree felony (§ 481.112(c))" :
  HS.ControlledSubstanceDelivery.gradeOn committed tested.group tested.weight = some (some .second)

-- Version in force on the governing date (a test of `versionOn` against the effective
-- dates of the enrolled bills).
#claim "Governed by §§ 481.112–481.114 as in force from 1 September 1994 (version v1994)" :
  HS.ControlledSubstanceDelivery.versionOn committed = some .v1994

end Cases.ExParteJohnson
