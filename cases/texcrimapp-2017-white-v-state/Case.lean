import TxLaw.Cases.Harness
import TxLaw.Rules.HS.ControlledSubstanceDelivery
open TxLaw.Rules TxLaw.Cases

/-! White v. State, 509 S.W.3d 307 (Tex. Crim. App. 2017). See case.md. -/

namespace Cases.WhiteVState

#date "the offense was committed (not stated; before the 2015 appeal)" (date 2014 1 1)
def committed : Day := date 2014 1 1

/-- "delivered less than a gram of methamphetamine". The exact weight is not in
the opinion; 500 mg stands for any weight under 1 gram. -/
def delivery : HS.ControlledSubstanceDelivery.Facts :=
  { group := .pg1, conduct := .deliver, weight := 500, childPresent := false }

#rules delivery committed

#claim "Delivery of less than one gram of a Penalty Group 1 substance is a state jail felony (§ 481.112(b))" :
  HS.ControlledSubstanceDelivery.gradeOn committed delivery.group delivery.weight = some (some .stateJail)

#claim "The band is § 481.112(b)" :
  HS.ControlledSubstanceDelivery.subOn committed delivery.group delivery.weight = some .b

end Cases.WhiteVState
