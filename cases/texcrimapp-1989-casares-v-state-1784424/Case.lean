import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.JuryChargeAndPunishment

/-! The facts of `cases/texcrimapp-1989-casares-v-state-1784424/case.md`, formalized. -/

namespace Cases.C1784424

def trialDay : Day := date 1986 1 2
#date "the case was tried (assumed; not stated)" trialDay

/-- The offense day is not stated. -/
def offenseDay : Day := date 1985 10 1

def casares : Convicted := { grade := .third, enhancement := .s1242a }

/-- The parole instruction complaint on appeal: no objection at trial. -/
def appeal : Review :=
  { trial := trialDay, appealDecided := date 1989 3 8, punishmentPhase := true }

#rules casares offenseDay trialDay
#rules appeal

#claim "Giving the § 4 instruction was error: none was lawfully owed (Rose)" :
  paroleCharge offenseDay trialDay casares = .notOwed

#claim "Not disposed of without a harm analysis (remanded)" :
  reversal appeal = none

#rejected "Court of appeals: the complaint was waived by the failure to object, so affirmed" :
  reversal appeal = some false

end Cases.C1784424
