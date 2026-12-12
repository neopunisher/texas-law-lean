import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
import TxLaw.Rules.PE.RepeatFelonyOffenders
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1980-watson-v-state-1501887/case.md`, formalized. -/

namespace Cases.C1501887

open CR.JuryChargeAndPunishment

#date "the offense was committed (about 12:30 a.m., 1 February 1977)" (date 1977 2 1)

/-- Aggravated robbery as the indictment alleged it. -/
def aggravatedRobbery : Offense :=
  { mental := .knowing, victim := "Marvin Currie",
    elements := ["threatens Marvin Currie with imminent bodily injury or death",
                 "uses or exhibits a deadly weapon, a shotgun",
                 "in the course of committing theft of one automobile",
                 "intent to obtain and maintain control of the property"] }

/-- Aggravated assault, §§ 22.01(a)(2), 22.02(a)(3): the requested lesser offense. -/
def aggravatedAssault : Offense :=
  { mental := .knowing, victim := "Marvin Currie",
    elements := ["threatens Marvin Currie with imminent bodily injury or death",
                 "uses or exhibits a deadly weapon, a shotgun"] }

/-- The only evidence: the State's. The appellant did not testify or offer any.
The intruder threatened the family with a shotgun, took the car keys while
searching the house and drove the car away without permission. This account
disputes no required fact. -/
def stateEvidence : Account := {}

#rules aggravatedAssault aggravatedRobbery stateEvidence

#claim "The State's proof of aggravated robbery also proved aggravated assault (art. 37.09(1))" :
  lesserIncluded aggravatedAssault aggravatedRobbery = true

#claim "No error in refusing the requested charge on aggravated assault" :
  defenseEntitled true aggravatedAssault aggravatedRobbery [stateEvidence] = false

/-- Punishment: one previous felony (robbery by assault, 1972) was alleged; the
burglary conviction was in evidence but not alleged. -/
def watson : PE.RepeatFelonyOffenders.Facts :=
  { grade := .first, priors := [{}] }

#rules watson

#claim "With the prior found true the jury could assess life or 15 to 99 years (§ 12.42(c))" :
  PE.RepeatFelonyOffenders.punishment watson = .lifeOrTerm 15

#claim "The 40 years assessed is within that range" :
  PE.RepeatFelonyOffenders.noShorter (.years 40)
    (PE.RepeatFelonyOffenders.minimum (PE.RepeatFelonyOffenders.punishment watson)) = true

end Cases.C1501887
