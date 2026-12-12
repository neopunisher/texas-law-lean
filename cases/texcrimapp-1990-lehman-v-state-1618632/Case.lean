import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.JuryChargeAndPunishment

/-! The facts of `cases/texcrimapp-1990-lehman-v-state-1618632/case.md`, formalized. -/

namespace Cases.C1618632

def trialDay : Day := date 1986 1 2
#date "the case was tried (assumed; not stated)" trialDay

/-- The offense day is not stated. -/
def offenseDay : Day := date 1985 10 1

def lehman : Convicted := { grade := .third }

/-- The parole instruction complaint: the jury gave the two year minimum. -/
def appeal : Review :=
  { trial := trialDay, appealDecided := date 1990 6 20, punishmentPhase := true,
    minimumPunishment := true }

#rules lehman offenseDay trialDay
#rules appeal

#claim "Giving the parole law charge was error: none was lawfully owed (Rose)" :
  paroleCharge offenseDay trialDay lehman = .notOwed

#claim "Affirmed: at minimum punishment the error does not reverse" :
  reversal appeal = some false

end Cases.C1618632
