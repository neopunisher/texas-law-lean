import TxLaw.Cases.Harness
import TxLaw.Rules.HS.ControlledSubstanceDelivery
open TxLaw.Rules TxLaw.Cases

/-! Williams v. State, 253 S.W.3d 673 (Tex. Crim. App. 2008). See case.md. -/

namespace Cases.WilliamsVState

#date "the offenses were committed (not stated; before the 2005 appeals)" (date 2004 1 1)
def committed : Day := date 2004 1 1

/-- Each of the three deliveries: "one gram or more, but less than four grams"
of cocaine. The exact weights are not in the opinion; 1 gram is the bottom of
the charged band (any weight in [1 g, 4 g) gives the same results). -/
def delivery : HS.ControlledSubstanceDelivery.Facts :=
  { group := .pg1, conduct := .deliver, weight := 1_000, childPresent := false }

#rules delivery committed

#claim "Delivery of 1 to 4 grams of cocaine is a second degree felony (§ 481.112(c))" :
  HS.ControlledSubstanceDelivery.gradeOn committed delivery.group delivery.weight = some (some .second)

#claim "The band charged is § 481.112(c)" :
  HS.ControlledSubstanceDelivery.subOn committed delivery.group delivery.weight = some .c

-- Version in force on the governing date (a test of `versionOn` against the effective
-- dates of the enrolled bills).
#claim "Governed by §§ 481.112–481.114 as in force from 1 September 1994 (version v1994)" :
  HS.ControlledSubstanceDelivery.versionOn committed = some .v1994

end Cases.WilliamsVState
