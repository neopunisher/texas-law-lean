import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1978-romo-v-state-1787952/case.md`, formalized. -/

namespace Cases.C1787952

open TxLaw.Rules.CR.JuryChargeAndPunishment

#date "the appeal was decided" (date 1978 7 19)
def decided : Day := date 1978 7 19

/-- The trial date is not stated; with no complaint it does not matter. -/
def tried : Day := date 1975 1 1

def review : Review :=
  { trial := tried, appealDecided := decided, complaint := none,
    lawNeverApplied := false, convictsOnUnallegedTheory := false }

#rules review

#claim "No objection, no fundamental error: the conviction is affirmed" :
  reversal { review with appealDecided := decided } = some false

#rejected "Earlier rehearing opinion: fundamental error, reversed without objection" :
  reversal { review with appealDecided := decided } = some true

end Cases.C1787952
