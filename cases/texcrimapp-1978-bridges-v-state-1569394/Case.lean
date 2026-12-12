import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.JuryChargeAndPunishment

/-! The facts of `cases/texcrimapp-1978-bridges-v-state-1569394/case.md`, formalized. -/

namespace Cases.C1569394

#date "the trial (assumed; not in the opinion)" (date 1976 6 1)
def trialDay : Day := date 1976 6 1
def decided : Day := date 1978 12 13

def alleged : List String := ["places in fear; exhibits a deadly weapon"]
def applied : List String :=
  ["places in fear; exhibits a deadly weapon",
   "causes bodily injury; exhibits a deadly weapon",
   "threatens; exhibits a deadly weapon",
   "places in fear; causes serious bodily injury",
   "causes bodily injury; causes serious bodily injury"]

def charge : Review :=
  { trial := trialDay, appealDecided := decided,
    complaint := none,
    convictsOnUnallegedTheory := applied.any (fun t => !alleged.contains t) }

#rules charge

#claim "Reversed: submitting unalleged theories of aggravated robbery is fundamental error" :
  reversal { charge with trial := trialDay, appealDecided := decided } = some true

end Cases.C1569394
