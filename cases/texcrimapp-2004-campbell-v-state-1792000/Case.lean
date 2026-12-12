import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
import TxLaw.Rules.HS.ControlledSubstanceDelivery
open TxLaw.Rules TxLaw.Cases

/-! Campbell v. State, 149 S.W.3d 149 (Tex. Crim. App. 2004). See case.md. -/

namespace Cases.C1792000

open TxLaw.Rules.CR

#date "the offense was committed" (date 2000 6 15)
def committed : Day := date 2000 6 15

/-- The offense charged and proved: knowingly possessing, with intent to
deliver, the methamphetamine found in the backpack. -/
def charged : JuryChargeAndPunishment.Offense :=
  { mental := .knowing,
    elements := ["possessed the methamphetamine in the backpack in the Cadillac",
                 "intent to deliver"] }

/-- The instruction requested: possession of the methamphetamine he said he had
in a toolbox at the motel. -/
def toolboxPossession : JuryChargeAndPunishment.Offense :=
  { mental := .knowing, elements := ["possessed the methamphetamine in the toolbox"] }

/-- Simple possession of the backpack drugs themselves. -/
def backpackPossession : JuryChargeAndPunishment.Offense :=
  { mental := .knowing,
    elements := ["possessed the methamphetamine in the backpack in the Cadillac"] }

/-- His testimony: the backpack and its drugs were his wife's. -/
def appellant : JuryChargeAndPunishment.Account :=
  { denies := ["possessed the methamphetamine in the backpack in the Cadillac"] }

/-- The charged conduct: 8.64 grams of methamphetamine (Penalty Group 1),
possessed with intent to deliver. -/
def backpack : HS.ControlledSubstanceDelivery.Facts :=
  { group := .pg1, conduct := .possessWithIntent, weight := 8_640, childPresent := false }

#rules toolboxPossession charged appellant
#rules backpack committed

#claim "Possession of the toolbox methamphetamine is not a lesser-included offense" :
  JuryChargeAndPunishment.lesserIncluded toolboxPossession charged = false

#claim "Simple possession of the same drugs is included in possession with intent to deliver" :
  JuryChargeAndPunishment.lesserIncluded backpackPossession charged = true

#claim "No lesser-included instruction was due, though requested" :
  JuryChargeAndPunishment.defenseEntitled true toolboxPossession charged [appellant] = false

#rejected "Appellant: he was entitled to the instruction on less than one gram" :
  JuryChargeAndPunishment.defenseEntitled true toolboxPossession charged [appellant] = true

#claim "8.64 grams falls in § 481.112(d), 4 to 200 grams, the band of the conviction" :
  HS.ControlledSubstanceDelivery.subOn committed backpack.group backpack.weight = some .d

end Cases.C1792000
