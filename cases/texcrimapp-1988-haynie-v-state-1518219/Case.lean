import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.JuryChargeAndPunishment

/-! The facts of `cases/texcrimapp-1988-haynie-v-state-1518219/case.md`, formalized. -/

namespace Cases.C1518219

#date "the offense was committed (stand-in: before August 1985)" (date 1985 6 1)

def offense : Day := date 1985 6 1
def trialDay : Day := date 1986 1 15
def murder : Convicted := { grade := .first, listed42A054 := true }

#rules murder offense

#claim "No parole instruction could lawfully be given at this trial" :
  paroleCharge offense trialDay murder = .notOwed

#rejected "Court of appeals: the parole instruction was properly given" :
  paroleCharge offense trialDay murder ≠ .notOwed

end Cases.C1518219
