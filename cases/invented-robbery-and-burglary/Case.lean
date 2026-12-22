import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RobberyAndBurglary
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.PE.RobberyAndBurglary

/-! The facts of `cases/invented-robbery-and-burglary/case.md`, formalized.
An invented example, not a decided case. -/

namespace Cases.InventedRobberyAndBurglary

#date "the events happen (invented)" (date 2026 3 14)

def nan : RobberyFacts :=
  { timing := .duringTheft, intendedToDeprive := true, intendedToGetOrKeep := true,
    harm := { physicalPain := true }, harmMental := .knowing, otherAge := 40 }

def oz : RobberyFacts :=
  { timing := .duringTheft, intendedToDeprive := true, intendedToGetOrKeep := true,
    threatened := true, putInFear := true, threatMental := .intentional, otherAge := 30,
    weapon := { possessed := true, firearm := true, shown := true, wielded := true } }

def pia : RobberyFacts :=
  { timing := .duringTheft, intendedToDeprive := true, intendedToGetOrKeep := true,
    threatened := true, putInFear := true, threatMental := .intentional, otherAge := 70 }

def house : Premises :=
  { enclosed := true, intendedForUse := true, adaptedForOvernight := true }
def store : Premises :=
  { enclosed := true, intendedForUse := true, openToPublic := true }
def warehouse : Premises :=
  { enclosed := true, intendedForUse := true }

def theftAim : Aim := { theft := true }

def quin : BurglaryFacts :=
  { premises := house, bodyInside := true, intentOnEntry := [theftAim],
    committed := [] }
def rex : BurglaryFacts :=
  { premises := store, consentGiven := true, bodyInside := true,
    entryMental := .intentional, committed := [theftAim] }
def sol : BurglaryFacts :=
  { premises := warehouse, bodyInside := true, intentOnEntry := [theftAim] }

#rules nan oz pia quin rex sol

#claim "Nan commits robbery" : robbery nan = true
#claim "Nan's robbery is a second degree felony" : robberyGrade nan = some Grade.second
#claim "Nan's bruising is not serious bodily injury, so not aggravated" : aggravatedRobbery nan = false

#claim "Oz commits aggravated robbery by exhibiting a deadly weapon" : aggravatedRobbery oz = true
#claim "Oz's offense is a first degree felony" : robberyGrade oz = some Grade.first

#claim "Pia commits aggravated robbery because the victim is 65 or older" : aggravatedRobbery pia = true
#claim "Pia's offense is a first degree felony" : robberyGrade pia = some Grade.first

#claim "Quin commits burglary" : burglary quin = true
#claim "Quin's burglary of a habitation to steal is a second degree felony (first degree needs a felony other than theft, § 30.02(d))" : burglaryGrade quin = some Grade.second

#claim "Rex does not commit burglary: the open store consented to his entry" : burglary rex = false

#claim "Sol commits burglary of a building" : burglary sol = true
#claim "Sol's burglary of a building, not a habitation, is a state jail felony" : burglaryGrade sol = some Grade.stateJail

end Cases.InventedRobberyAndBurglary
