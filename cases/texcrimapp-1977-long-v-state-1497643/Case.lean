import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1977-long-v-state-1497643/case.md`, formalized. -/

namespace Cases.C1497643

open CR.JuryChargeAndPunishment

#date "the trial (assumed; not in the opinion)" (date 1975 10 1)
def trialDay : Day := date 1975 10 1
def decided : Day := date 1977 4 6

/-- The theory the indictment pleaded: § 31.03(b)(1). -/
def alleged : List String := ["without the owner's effective consent"]
/-- The theory the charge submitted: § 31.03(b)(2). -/
def applied : List String := ["property stolen by another, knowing it was stolen"]

def charge : Review :=
  { trial := trialDay, appealDecided := decided,
    complaint := none,
    convictsOnUnallegedTheory := applied.any (fun t => !alleged.contains t) }

#rules charge

#claim "Reversed: conviction submitted on a theory not charged, without objection" :
  reversal { charge with trial := trialDay, appealDecided := decided } = some true

end Cases.C1497643
