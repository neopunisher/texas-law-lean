import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RepeatFelonyOffenders
import TxLaw.Rules.PE.RobberyAndBurglary
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1976-watson-v-state-1727193/case.md`, formalized. -/

namespace Cases.C1727193

open PE.RepeatFelonyOffenders
open PE.RobberyAndBurglary

#date "the robbery was committed" (date 1974 8 14)
def committed : Day := date 1974 8 14

/-- The hold-up of the service station; no weapon shown. -/
def holdup : RobberyFacts := { threatened := true, threatMental := .intentional }

#rules holdup committed

#claim "Robbery, a second degree felony" :
  robberyGradeOn committed holdup = some .second

/-- Robbery (second degree) with the prior felony conviction for sale of heroin. -/
def enhanced : Facts := { grade := .second, priors := [{}] }

#rules enhanced

#claim "Robbery may be enhanced under § 12.42: punished as a first degree felony" :
  punishment enhanced = .forGrade .first

#rejected "Appellant: § 12.42 does not reach robbery, punished as second degree" :
  punishment enhanced = .forGrade .second

end Cases.C1727193
