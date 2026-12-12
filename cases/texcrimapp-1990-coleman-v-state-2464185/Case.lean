import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.JuryChargeAndPunishment

/-! The facts of `cases/texcrimapp-1990-coleman-v-state-2464185/case.md`, formalized. -/

namespace Cases.C2464185

#date "the trial (stand-in: between the offense and the 1987 appeal)" (date 1986 6 1)
def offense : Day := date 1985 8 14
def trialDay : Day := date 1986 6 1

/-- Aggravated robbery, first degree; punishment assessed by the jury. -/
def aggravatedRobberyCount : Convicted := { grade := .first, listed42A054 := true }

#rules aggravatedRobberyCount offense trialDay

#claim "The parole instruction under art. 37.07, § 4 as then enacted was not lawfully owed" :
  paroleCharge offense trialDay aggravatedRobberyCount = .notOwed

#rejected "Court of appeals: the § 4 instruction was one the court could give" :
  paroleCharge offense trialDay aggravatedRobberyCount = .halfOrThirty

end Cases.C2464185
