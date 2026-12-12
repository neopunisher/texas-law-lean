import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1977-sutton-v-state-1498029/case.md`, formalized. -/

namespace Cases.C1498029

open TxLaw.Rules.CR.JuryChargeAndPunishment

#date "the offense was committed" (date 1975 7 23)

/-- Aggravated assault on a peace officer, as indicted. -/
def aggravatedAssaultOfficer : Offense :=
  { mental := .intentional, injury := 1, victim := "Officer Smith",
    elements := ["the victim is a peace officer",
      "the officer is lawfully discharging an official duty",
      "knows or has been informed the victim is a peace officer"] }

/-- Resisting arrest, § 38.03(a), as the court lists its elements. -/
def resistingArrest : Offense :=
  { mental := .intentional, injury := 0, victim := "Officer Smith",
    elements := ["the victim is a peace officer",
      "knows or has been informed the victim is a peace officer",
      "prevents or obstructs an arrest or search",
      "uses force against the peace officer"] }

#rules resistingArrest aggravatedAssaultOfficer

#disputed "Resisting arrest is a lesser included offense of aggravated assault on a peace officer"
  "art. 37.09(1) asks for the same or less than the facts required for the offense charged; preventing or obstructing an arrest is not required to establish aggravated assault. The court looked to the evidence of this case (Day v. State); Hall v. State (2007) adopted the pleadings approach." :
  lesserIncluded resistingArrest aggravatedAssaultOfficer = true

#claim "Refusing the requested lesser-offense charge is reversible" :
  refusedLesserReverses true false = some true

end Cases.C1498029
