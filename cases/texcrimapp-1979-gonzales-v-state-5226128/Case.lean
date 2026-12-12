import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.JuryChargeAndPunishment

/-! The facts of `cases/texcrimapp-1979-gonzales-v-state-5226128/case.md`, formalized. -/

namespace Cases.C5226128

#date "the trial (assumed; not in the opinion)" (date 1977 6 1)
def trialDay : Day := date 1977 6 1
def decided : Day := date 1979 3 28

def alleged : List String := ["threatens and places in fear; uses a deadly weapon (knife)"]
def applied : List String :=
  ["threatens and places in fear; uses a deadly weapon (knife)",
   "causes serious bodily injury"]

def charge : Review :=
  { trial := trialDay, appealDecided := decided,
    complaint := none,
    convictsOnUnallegedTheory := applied.any (fun t => !alleged.contains t) }

#rules charge

#claim "Reversed: conviction authorized on a theory not charged, with no objection at trial" :
  reversal { charge with trial := trialDay, appealDecided := decided } = some true

#rejected "State: under Williams the charge is not fundamentally defective, so the judgment stands" :
  reversal { charge with trial := trialDay, appealDecided := decided } = some false

end Cases.C5226128
