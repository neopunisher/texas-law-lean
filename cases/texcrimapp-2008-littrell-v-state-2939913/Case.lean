import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.CR.JuryChargeAndPunishment

/-! The facts of `cases/texcrimapp-2008-littrell-v-state-2939913/case.md`, formalized. -/

namespace Cases.C2939913

#date "the offenses were committed" (date 2003 11 10)

/-- The elements of aggravated robbery as Count Two pleads it. -/
def robberyElements : List String :=
  ["in the course of committing theft", "intent to obtain or maintain control of the property",
   "threatens or places in fear of imminent bodily injury or death",
   "uses or exhibits a deadly weapon (firearm)"]

/-- Count Two: aggravated robbery. -/
def aggravatedRobbery : Offense :=
  { mental := .knowing, injury := 0, victim := "the complainant", elements := robberyElements }

/-- The attempted aggravated robbery Count One also alleges. -/
def attemptedAggravatedRobbery : Offense := { aggravatedRobbery with attempt := true }

/-- Count One: felony murder, with aggravated robbery as the felony. -/
def felonyMurder : Offense :=
  { mental := .knowing, injury := 3, victim := "the complainant",
    elements := robberyElements ++
      ["act clearly dangerous to human life (discharging a firearm)", "causes death"] }

/-- Murder under § 19.02(b)(1), which the State did not plead. -/
def intentionalMurder : Offense :=
  { mental := .knowing, injury := 3, victim := "the complainant", elements := ["causes death"] }

#rules aggravatedRobbery felonyMurder

#claim "Aggravated robbery as pled is a lesser included offense of the felony murder as pled" :
  lesserIncluded aggravatedRobbery felonyMurder = true

#rejected "Court of appeals: each requires a fact the other does not, so not included" :
  lesserIncluded aggravatedRobbery felonyMurder = false

#claim "Attempted aggravated robbery is included in aggravated robbery (art. 37.09(4))" :
  lesserIncluded attemptedAggravatedRobbery aggravatedRobbery = true

#claim "It would not be included in intentional or knowing murder" :
  lesserIncluded aggravatedRobbery intentionalMurder = false

end Cases.C2939913
