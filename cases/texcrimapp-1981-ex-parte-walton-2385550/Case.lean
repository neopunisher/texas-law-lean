import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RobberyAndBurglary
import TxLaw.Rules.CR.JuryChargeAndPunishment
import TxLaw.Rules.PE.RepeatFelonyOffenders
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1981-ex-parte-walton-2385550/case.md`, formalized. -/

namespace Cases.C2385550

def committed : Day := date 1975 7 18
#date "the offense was committed (18 July 1975)" committed

/-- The first indictment's theory: theft with bodily injury knowingly caused. -/
def asRobbery : PE.RobberyAndBurglary.RobberyFacts :=
  { harm := { physicalPain := true }, harmMental := .knowing }

/-- The second indictment's added word: the injury was "serious". It is taken as
a substantial risk of death. -/
def asAggravated : PE.RobberyAndBurglary.RobberyFacts :=
  { harm := { physicalPain := true, substantialRiskOfDeath := true }, harmMental := .knowing }

#rules asRobbery committed

#claim "Robbery is a second degree felony (§ 29.02(b))" :
  PE.RobberyAndBurglary.robberyGradeOn committed asRobbery = some .second

#claim "Alleging serious bodily injury makes it aggravated robbery, first degree (§ 29.03)" :
  PE.RobberyAndBurglary.robberyGradeOn committed asAggravated = some .first

def robberyElements : CR.JuryChargeAndPunishment.Offense :=
  { mental := .knowing, injury := 1, victim := "the complainant",
    elements := ["in the course of committing theft",
                 "intent to obtain or maintain control of the property"] }

def aggravatedElements : CR.JuryChargeAndPunishment.Offense :=
  { robberyElements with injury := 2 }

#rules robberyElements aggravatedElements

#claim "Robbery is a lesser included offense of aggravated robbery, so the conviction is proper" :
  CR.JuryChargeAndPunishment.lesserIncluded robberyElements aggravatedElements = true

/-- The two prior felony convictions of the first trial, which was punished
under § 12.42(d), so they are taken to be in sequence. -/
def priors : List PE.RepeatFelonyOffenders.Prior :=
  [{ offenseDay := day 1965 1 1, daysToFinal := 365 },
   { offenseDay := day 1970 1 1, daysToFinal := 365 }]

def firstIndictment : PE.RepeatFelonyOffenders.Facts := { grade := .second, priors := priors }
def secondIndictment : PE.RepeatFelonyOffenders.Facts := { grade := .first, priors := priors }

#rules firstIndictment

#claim "With the two priors alleged, robbery and aggravated robbery carried the same penalty" :
  PE.RepeatFelonyOffenders.punishment firstIndictment =
    PE.RepeatFelonyOffenders.punishment secondIndictment

#claim "That penalty was automatic life (§ 12.42(d))" :
  PE.RepeatFelonyOffenders.punishment firstIndictment = .life

end Cases.C2385550
