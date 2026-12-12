import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.JuryChargeAndPunishment

/-! The facts of `cases/texcrimapp-1978-whitlow-v-state-2419952/case.md`, formalized. -/

namespace Cases.C2419952

/- The trial date is not stated; it followed the offense of 4 March 1976. -/
#date "the trial (assumed; not in the opinion)" (date 1976 7 1)
def trialDay : Day := date 1976 7 1
def decided : Day := date 1978 6 28

/-- The theory of burglary the indictment pleaded (§ 30.02(a)(3)). -/
def alleged : List String := ["entry and commission of theft"]
/-- The theory the application paragraph submitted (§ 30.02(a)(1)). -/
def applied : List String := ["entry with intent to commit theft"]

def charge : Review :=
  { trial := trialDay, appealDecided := decided,
    complaint := none,
    convictsOnUnallegedTheory := applied.any (fun t => !alleged.contains t) }

#rules charge

#claim "Reversed: a charge on a theory of burglary not alleged is fundamental error, without objection" :
  reversal { charge with trial := trialDay, appealDecided := decided } = some true

end Cases.C2419952
